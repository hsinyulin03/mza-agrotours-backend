# Puesta en producción (EC2 + Docker Compose)

El backend y Redis corren como contenedores en una instancia EC2 **t4g (Graviton, ARM64)**, orquestados con Docker Compose. Postgres está en RDS. Delante hay un nginx instalado en la EC2 que hace de reverse proxy al backend.

Cada push a `main` dispara el pipeline de GitHub Actions: compila, corre los tests, publica una imagen en GHCR y la deploya por SSH.

## Cómo funciona

```
push a main
  └─ build    (GitHub)   compila, corre tests, sube backend-jar como artifact
      └─ image  (GitHub)   arma la imagen y la publica como ghcr.io/hsinyulin03/mza-agrotours-backend:<sha>
          └─ deploy (GitHub)   ssh → sudo /usr/local/bin/agrotours-deploy <sha>     (en la EC2)
                                 ├─ docker compose pull backend    (baja la imagen de ese sha)
                                 ├─ escribe el tag nuevo en .env y hace docker compose up -d
                                 ├─ espera hasta 180 s un 2XX de /actuator/health/readiness
                                 ├─ si responde: guarda el tag en last-good-tag
                                 └─ si no: vuelve al tag de last-good-tag y el job falla igual
```

```
Internet ──443──▶ nginx (EC2) ──▶ 127.0.0.1:8080 ──▶ [backend] ──▶ [redis]   (red interna de Compose)
                                                        └──────▶ RDS (Postgres)
```

Redis no publica ningún puerto: solo lo ve el backend, dentro de la red de Compose. El backend publica el 8080 únicamente en `127.0.0.1`, así que desde afuera solo se llega por nginx.

| Archivo del repo | Dónde se instala | Quién lo usa |
|---|---|---|
| `.github/workflows/ci.yml` | — | GitHub Actions, en cada push |
| `Dockerfile` | — | el job `image`, para armar la imagen |
| `deploy/agrotours-deploy.sh` | `/usr/local/bin/agrotours-deploy` | el pipeline, por SSH |
| `deploy/docker-compose.prod.yml` | `/opt/agrotours/docker-compose.yml` | el script de deploy y vos, para operar |
| `deploy/agrotours.env.example` | `/etc/agrotours/agrotours.env` (con valores reales) | Compose, al crear el contenedor del backend |

El pipeline **solo manda el sha del commit**. El script, el compose y el `.env` se copian a mano una vez. Si cambiás alguno en el repo, hay que volver a copiarlo a la EC2 (ver [Mantenimiento](#mantenimiento)).

### Por qué el usuario `deploy` no está en el grupo `docker`

Quien puede hablar con el daemon de Docker es root en la práctica: le basta con levantar un contenedor que monte `/` del host. Por eso `deploy` no está en el grupo `docker`. Solo puede ejecutar `sudo /usr/local/bin/agrotours-deploy <sha>`, y ese script es de root, valida que el argumento sea un sha y usa un compose que el pipeline no puede tocar. Si se filtra la clave SSH, lo peor que puede pasar es que alguien deploye una imagen publicada en GHCR, no que tome control de la instancia.

## 1. Instancia y red

1. Lanzá la instancia con una AMI **arm64**. Los comandos de esta guía son para **Amazon Linux 2023**; en Ubuntu, ver la nota del paso 2.
   - La imagen del backend se arma para arm64 (el job `image` corre en un runner ARM). Si algún día se cambia a una instancia x86, hay que cambiar el `runs-on` de ese job.
   - Elegí el tamaño pensando en la memoria: Java, Redis y nginx comparten la instancia. Con un `t4g.small` (2 GB), `-Xmx768m` es un punto de partida razonable; un `t4g.micro` (1 GB) queda muy justo.
2. Asignale una **Elastic IP**. Sin IP fija, la dirección cambia cada vez que se para la instancia y el deploy deja de encontrarla.
3. Security group de la EC2:
   - **22 (SSH)**: abierto, porque las IPs de los runners de GitHub cambian. Lo protege la clave.
   - **80 / 443**: abiertos, para nginx.
   - **8080 y 6379**: cerrados. Igualmente no se publican hacia afuera.
4. Security group de **RDS**: permitir el **5432** solo desde el security group de la EC2.

## 2. Configurar la EC2 (una sola vez)

### Docker y Compose

```bash
sudo dnf install -y docker
sudo systemctl enable --now docker

# Amazon Linux no trae el plugin de Compose en sus repos
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -fsSL https://github.com/docker/compose/releases/download/v5.7.0/docker-compose-linux-$(uname -m) \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
docker compose version
```

En Ubuntu, instalá Docker desde el repositorio oficial de Docker, que ya incluye `docker-compose-plugin`.

`systemctl enable docker` hace que Docker arranque al bootear la instancia, y `restart: unless-stopped` en el compose levanta los contenedores cuando arranca Docker.

### Usuario de deploy, script y compose

Copiá a la instancia la carpeta `deploy/` y el `firebase-service-account.json` (por ejemplo con `scp` a tu home), y desde ahí ejecutá:

```bash
sudo useradd --create-home deploy
sudo -u deploy mkdir -p /home/deploy/.ssh
sudo chmod 700 /home/deploy/.ssh

sudo mkdir -p /opt/agrotours /etc/agrotours
sudo install -m 755 agrotours-deploy.sh /usr/local/bin/agrotours-deploy
sudo install -m 644 docker-compose.prod.yml /opt/agrotours/docker-compose.yml

# Permitir que deploy ejecute SOLO el script (el script valida el argumento)
echo 'deploy ALL=(root) NOPASSWD: /usr/local/bin/agrotours-deploy *' | sudo tee /etc/sudoers.d/agrotours-deploy
sudo chmod 440 /etc/sudoers.d/agrotours-deploy
sudo visudo -c
```

### Configuración y credenciales

```bash
sudo install -m 600 agrotours.env.example /etc/agrotours/agrotours.env

# El contenedor corre con uid 10001 (ver Dockerfile) y necesita leer este archivo
sudo install -m 640 -o root -g 10001 firebase-service-account.json /etc/agrotours/

sudo nano /etc/agrotours/agrotours.env
```

- `DATASOURCE_URL` apunta al endpoint de RDS.
- `JAVA_TOOL_OPTIONS` ajustalo a la memoria de la instancia, dejando lugar para Redis y nginx.
- `SPRING_PROFILES_ACTIVE`, `REDIS_HOST`, `REDIS_PORT`, `GOOGLE_APPLICATION_CREDENTIALS` y `TZ` **no van en el `.env`**: los fija el compose, porque dependen de cómo está armado.
- No dejes copias del `.env` ni del JSON de Firebase en tu home después de instalarlos.

### Acceso a GHCR

Después del primer push, revisá la visibilidad del paquete en GitHub (perfil u organización → Packages → `mza-agrotours-backend` → Package settings). Si es **público**, la EC2 lo baja sin credenciales y este paso no hace falta. La imagen no contiene secretos (la configuración entra por el `.env`), pero sí el código compilado; como el repo ya es público, eso no expone nada nuevo.

Si el paquete es **privado**, la EC2 necesita credenciales para bajarlo. Creá un **Personal Access Token (classic)** con **solo** el scope `read:packages`, de una cuenta con acceso al repo, y logueá a Docker **como root**, que es quien ejecuta el script:

```bash
sudo docker login ghcr.io -u <usuario-de-github>
# pegar el token cuando pide password
```

Queda guardado en `/root/.docker/config.json`.

### Dominio, nginx y HTTPS

| Dominio | Qué es | Dónde apunta |
|---|---|---|
| `api.agrotours.com.ar` | este backend | registro A → Elastic IP de la EC2 del back |
| `agrotours.com.ar`, `www.agrotours.com.ar` | el frontend | la EC2 del front (ver su propia guía) |

nginx está instalado directamente en la EC2, no en un contenedor. Un server block mínimo, en `/etc/nginx/conf.d/api.agrotours.com.ar.conf`:

```nginx
server {
    listen 80;
    server_name api.agrotours.com.ar;

    client_max_body_size 1m;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Los archivos no pasan por el backend: el navegador los sube directo al bucket con URLs prefirmadas. Por eso alcanza con un `client_max_body_size` chico.

Con el registro A ya propagado, sacá el certificado. certbot agrega el bloque 443 y la redirección desde el 80:

```bash
sudo dnf install -y certbot python3-certbot-nginx
sudo certbot --nginx -d api.agrotours.com.ar
sudo nginx -t && sudo systemctl reload nginx
```

### Mercado Pago

En el panel de la aplicación de Mercado Pago (Tus integraciones → la app del marketplace):

- **Redirect URL de OAuth**: `https://api.agrotours.com.ar/mercadopago/oauth/callback`. Tiene que coincidir **exactamente** con `MP_OAUTH_REDIRECT_URI`, o el intercambio del código falla.
- **Webhooks**: URL `https://api.agrotours.com.ar/mercadopago/webhooks/pagos`, en modo productivo y con el evento de pagos. La clave secreta que genera el panel va en `MP_WEBHOOK_SECRET`.

Las otras dos URLs (`MP_OAUTH_FRONT_RETORNO_URL` y `MP_CHECKOUT_BACK_URL`) apuntan al front y no se registran en el panel. El backend se las pasa a Mercado Pago en cada request.

## 3. Clave SSH del pipeline

En tu máquina, generá una clave **exclusiva para el deploy**, sin passphrase:

```bash
ssh-keygen -t ed25519 -f agrotours-deploy -N "" -C "github-actions"
```

En la EC2, instalá la parte pública para el usuario `deploy`:

```bash
sudo tee /home/deploy/.ssh/authorized_keys < agrotours-deploy.pub
sudo chown deploy:deploy /home/deploy/.ssh/authorized_keys
sudo chmod 600 /home/deploy/.ssh/authorized_keys
```

Sacá la huella del host. Va a ser el secret `EC2_KNOWN_HOSTS`, que evita que el pipeline se conecte a un servidor impostor:

```bash
ssh-keyscan -t ed25519 <ELASTIC_IP>
```

Probá que funcione desde tu máquina:

```bash
ssh -i agrotours-deploy deploy@<ELASTIC_IP> sudo /usr/local/bin/agrotours-deploy
```

Tiene que fallar con `Uso: agrotours-deploy <sha completo del commit>`. Eso confirma que el SSH y el sudo andan.

## 4. Configurar GitHub

En **Settings → Environments**, creá el environment `production`:

| Tipo | Nombre | Valor |
|---|---|---|
| Secret | `EC2_SSH_KEY` | contenido completo del archivo `agrotours-deploy` (la clave privada) |
| Secret | `EC2_KNOWN_HOSTS` | salida de `ssh-keyscan` del paso 3 |
| Variable | `EC2_HOST` | la Elastic IP o el dominio |

En el mismo environment:

- **Deployment branches**: limitá a `main`. Así los secrets solo existen para jobs que corren sobre `main`.
- **Required reviewers** (opcional): cada deploy espera la aprobación manual de alguien.

La publicación en GHCR no necesita secrets: el job `image` usa el `GITHUB_TOKEN` del workflow con permiso `packages: write`. La imagen queda vinculada al repo por el label `org.opencontainers.image.source`.

Una vez cargados los secrets, borrá la clave privada de tu máquina o guardala en un gestor de contraseñas.

## 5. Primer deploy

Hacé push o mergeá a `main` y seguí los jobs **Publish image** y **Deploy to EC2** en la pestaña Actions. En la EC2:

```bash
cd /opt/agrotours
sudo docker compose ps
sudo docker compose logs -f backend
```

Flyway aplica las migraciones al arrancar, así que **cada deploy migra la base de producción**. Si una migración falla, el backend no levanta y el job falla con los últimos logs.

## 6. Administrador líder

Se hace una sola vez, después del primer deploy y antes de anunciar la plataforma. El líder se registra como cualquier usuario y `AdminLiderSeeder` lo promueve al arrancar:

1. Registrate desde el front con la cuenta del líder.
2. Copiá el **User UID** de esa cuenta desde la consola de Firebase (Authentication → Users).
3. Cargalo en el `.env` y recreá el contenedor:
   ```bash
   sudo nano /etc/agrotours/agrotours.env   # ADMIN_LIDER_FIREBASE_UID=<uid>
   cd /opt/agrotours && sudo docker compose up -d --force-recreate backend
   sudo docker compose logs --tail 200 backend | grep -i "líder"
   ```
   Tiene que aparecer `Administrador líder creado`.
4. Entrá al panel de administración para confirmarlo y volvé a dejar `ADMIN_LIDER_FIREBASE_UID` vacía. El cambio se aplica la próxima vez que se recree el contenedor.

Si ya hay un líder vigente, el seeder no hace nada, aunque la variable tenga otro UID: no sirve para cambiar de líder ni para crear un segundo.

## Operación

Todos los comandos se corren desde `/opt/agrotours`.

| Qué | Comando |
|---|---|
| Estado de los contenedores | `sudo docker compose ps` |
| Logs en vivo del backend | `sudo docker compose logs -f backend` |
| Últimos logs | `sudo docker compose logs --tail 200 backend` |
| Reiniciar el backend | `sudo docker compose restart backend` |
| Versión deployada | `cat .env` |
| Última versión que pasó el readiness check | `cat last-good-tag` |
| Abrir redis-cli | `sudo docker compose exec redis redis-cli` |

Después de editar `/etc/agrotours/agrotours.env`, un `restart` **no alcanza**: las variables se leen al crear el contenedor. Hay que recrearlo:

```bash
sudo docker compose up -d --force-recreate backend
```

### Volver a la versión anterior

Si un deploy no queda listo, el script vuelve solo a la versión de `last-good-tag` y el job queda en rojo igual. Para volver a mano a cualquier sha con imagen en GHCR:

```bash
sudo /usr/local/bin/agrotours-deploy <sha>
```

Si la versión nueva aplicó migraciones, la vieja tiene que seguir siendo compatible con el esquema nuevo: las migraciones siguen el patrón expand/contract, y la contracción (borrar o renombrar columnas) va en un deploy aparte.

### Limpieza de imágenes

Después de cada deploy exitoso, el script borra las imágenes sin usar con más de 7 días. Si hace falta una de esas, se vuelve a bajar de GHCR.

## Mantenimiento

Estos archivos no los actualiza el pipeline. Si cambian en el repo:

- **Script de deploy**
  ```bash
  sudo install -m 755 agrotours-deploy.sh /usr/local/bin/agrotours-deploy
  ```
- **Compose**
  ```bash
  sudo install -m 644 docker-compose.prod.yml /opt/agrotours/docker-compose.yml
  cd /opt/agrotours && sudo docker compose up -d
  ```
- **Variables de entorno**: cuando se agrega una variable nueva en `application-prod.properties`, sumala también a `agrotours.env.example`. Después:
  ```bash
  sudo nano /etc/agrotours/agrotours.env
  cd /opt/agrotours && sudo docker compose up -d --force-recreate backend
  ```
  Un deploy con una variable nueva que falta en la EC2 va a fallar al arrancar.

## Probar la imagen en local

```bash
./gradlew bootJar
mkdir -p /tmp/agrotours-context
cp build/libs/backend-0.0.1-SNAPSHOT.jar /tmp/agrotours-context/app.jar
docker build -f Dockerfile -t agrotours-backend:local /tmp/agrotours-context
```

En una PC x86 esto arma una imagen x86: sirve para probar en local, pero no para la EC2. El contexto de build es una carpeta que solo contiene el jar. Así no se cuelan en la imagen archivos del repo, como el JSON de Firebase.

## Problemas comunes

| Síntoma | Causa probable |
|---|---|
| `Host key verification failed` | `EC2_KNOWN_HOSTS` no coincide; la instancia se recreó o cambió la IP |
| `Permission denied (publickey)` | `authorized_keys` mal instalado (dueño o permisos) o `EC2_SSH_KEY` incompleto |
| `sudo: a password is required` | falta `/etc/sudoers.d/agrotours-deploy` o el script no está en `/usr/local/bin/agrotours-deploy` |
| `unauthorized` o `denied` al hacer pull | falta el `docker login ghcr.io` como root, o el token venció o no tiene `read:packages` |
| `<sha> no quedó listo en 180s` | revisar los logs que imprime el job: suele ser una variable faltante, RDS inaccesible (security group) o una migración de Flyway que falló |
| `Could not resolve placeholder '...'` en los logs | falta esa variable en `/etc/agrotours/agrotours.env` |
| Error leyendo el JSON de Firebase | permisos del archivo: tiene que ser legible por el gid 10001 |
| `No hay un usuario vigente con el UID de ADMIN_LIDER_FIREBASE_UID` | el UID está mal copiado o la cuenta no completó el registro en el front |
| `ya es administrador con otro rol` | esa cuenta ya es admin: hay que dar de baja ese administrador o usar otra cuenta |

## Pendientes

- Más adelante: reemplazar SSH por OIDC + SSM para no exponer el puerto 22.
