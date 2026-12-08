<p align="center">
  <img src="docs/assets/readme-logo.svg" width="420" alt="Mendoza AgroTours — Front">
</p>

# Mendoza AgroTours — Backend

Plataforma de agroturismo de Mendoza. Conecta a visitantes que quieren conocer fincas, bodegas y establecimientos productivos con los productores que los abren al público.

Este repo es la API REST (Spring Boot). El front (Next.js) vive en un repo aparte, `mza-agrotours-frontend`.

## De qué trata

La plataforma tiene tres espacios, cada uno con su propio control de acceso. El backend expone los endpoints de los tres:

| Espacio | Ruta del front | Para quién | Qué se hace |
|---|---|---|---|
| **Sitio** | `/` | Visitantes | Explorar actividades y establecimientos, reservar y pagar con Mercado Pago, ver sus reservas, recetas y cultivos, reportar incidencias |
| **Panel** | `/panel` | Productores | Gestionar sus establecimientos: actividades y disponibilidad, reservas, reembolsos, chats con visitantes, estadísticas, productores y roles del equipo |
| **Admin** | `/admin` | Administradores | Aprobar solicitudes de establecimientos, gestionar cultivos, recetas, FAQ, parámetros, roles, deudas e incidencias |

Los permisos de productor son **por establecimiento**: un mismo usuario puede tener roles distintos en cada finca.

## Stack

- **Java 17** + **Spring Boot 3.5** (Web, Security, Data JPA, Validation, Mail, Actuator), con Gradle
- **PostgreSQL 16**, con migraciones de **Flyway**
- **Redis** (cache)
- **Firebase Admin**: valida los ID tokens del front y escribe en Realtime Database (chats y notificaciones)
- **Mercado Pago**: Checkout Pro para cobrar las reservas y OAuth para vincular la cuenta de cada productor (marketplace)
- **Object storage S3 compatible** (AWS SDK v2): RustFS en local, S3 en producción
- **MapStruct** + **Lombok**, **springdoc-openapi** (Swagger UI)
- **JUnit 5** + **Testcontainers** para tests de integración

## Requisitos

- **JDK 17**. No hace falta instalar Gradle: el repo trae el wrapper (`./gradlew`).
- **Docker** con Compose, para levantar Postgres, Redis, Mailpit y RustFS en local, y para correr los tests.
- Un proyecto de **Firebase** con Authentication y Realtime Database. Tiene que ser el mismo que usa el front: el front emite los ID tokens y el backend los valida (ver [Firebase](#firebase)).
- Credenciales de una aplicación de **Mercado Pago** (pueden ser de prueba).

## Instalación

```bash
git clone <url-del-repo> mza-agrotours-backend
cd mza-agrotours-backend
cp .env.example .env
```

Completá `.env` (ver la sección siguiente) y dejá el JSON de la service account de Firebase en la raíz como `firebase-service-account.json` (está en el `.gitignore`).

Levantá los servicios de apoyo:

```bash
docker compose -f docker-compose.dev.yml up -d
```

| Servicio | Puerto | Para qué |
|---|---|---|
| Postgres | 5432 | Base de datos (`mza-agrotours-bd`) |
| Redis | 6379 | Cache |
| Mailpit | 1025 (SMTP), [8025](http://localhost:8025) (web) | Atrapa los mails que manda la app |
| RustFS | 9000 (API), [9001](http://localhost:9001) (consola) | Bucket de archivos. `rustfs-init` crea el bucket `mza-agrotours` y su policy de lectura pública |

Spring no lee el `.env` por su cuenta. Elegí una de estas formas:

- **IntelliJ**: en la configuración de ejecución de `BackendApplication`, cargá el archivo `.env` en *Environment variables*.
- **Terminal (bash)**:
  ```bash
  set -a; source .env; set +a
  ./gradlew bootRun
  ```

La API queda en [http://localhost:8080](http://localhost:8080). Al arrancar, Flyway crea o migra el esquema.

- Swagger UI: [http://localhost:8080/swagger-ui.html](http://localhost:8080/swagger-ui.html)
- Health: [http://localhost:8080/actuator/health/readiness](http://localhost:8080/actuator/health/readiness)

Para usar la app de punta a punta, levantá también el front apuntando a este backend (`NEXT_PUBLIC_API_URL=http://localhost:8080`).

## Variables de entorno

Todas están documentadas en [`.env.example`](.env.example), con qué pasa si falta cada una. Los defaults son del perfil `dev` y coinciden con `docker-compose.dev.yml`. En `prod` no hay defaults.

| Variable | Obligatoria | Para qué |
|---|---|---|
| `SPRING_PROFILES_ACTIVE` | No (default `dev`) | Perfil: `dev` o `prod` |
| `DATASOURCE_URL`, `_USER`, `_PASS` | Sí* | Conexión a Postgres |
| `REDIS_HOST`, `REDIS_PORT` | Sí* | Conexión a Redis |
| `CORS_ALLOWED_ORIGINS` | No | Orígenes permitidos, separados por coma. En dev, `*` |
| `GOOGLE_APPLICATION_CREDENTIALS` | Sí | Ruta al JSON de la service account de Firebase |
| `FIREBASE_DATABASE_URL` | Sí* | Realtime Database (chats y notificaciones) |
| `ADMIN_LIDER_FIREBASE_UID` | No | UID a promover a Administrador Líder al arrancar |
| `OBJECT_STORAGE_ENDPOINT`, `_REGION`, `_BUCKET`, `_ACCESS_KEY`, `_SECRET_KEY` | Sí* | Bucket de archivos |
| `OBJECT_STORAGE_PUBLIC_BASE_URL` | No | Raíz pública del bucket. Vacía: todas las URLs salen firmadas |
| `MAIL_HOST`, `MAIL_PORT` | Sí* | SMTP. En dev, Mailpit |
| `FRONT_URL` | Sí* | URL del front, para los links de los mails |
| `OPENWEATHER_API_KEY` | No | Clima. Vacía: el clima no anda |
| `CIFRADO_TOKENS_CLAVE` | Sí* | Clave AES-256 para cifrar los tokens OAuth de Mercado Pago |
| `ACCESS_TOKEN_MP` | Sí | Access token de la aplicación de Mercado Pago |
| `MP_CLIENT_ID`, `MP_CLIENT_SECRET` | Sí | OAuth de Mercado Pago (vinculación de productores) |
| `MP_OAUTH_REDIRECT_URI` | Sí* | Callback de OAuth. Tiene que coincidir con la cargada en la app de MP |
| `MP_OAUTH_FRONT_RETORNO_URL`, `MP_CHECKOUT_BACK_URL` | Sí* | Pantallas del front a las que vuelve el usuario desde Mercado Pago |
| `MP_WEBHOOK_URL`, `MP_WEBHOOK_SECRET` | No | Webhook de pagos. Vacío: los pagos se confirman por polling |

\* Tiene default en `dev`, así que en local sólo hace falta si tu entorno difiere. En `prod` es obligatoria.

Las variables que sólo lee `prod` (`MAIL_USER`, `MAIL_PASS`, `MAIL_FROM`, `OBJECT_STORAGE_PATH_STYLE`, `LOG_DIR`) están al final del `.env.example` y en [`deploy/agrotours.env.example`](deploy/agrotours.env.example).

Si falta una variable sin default, la app **no arranca** y el log nombra la propiedad que no pudo resolver.

### Firebase

El front y el backend tienen que usar **el mismo proyecto de Firebase**. El front inicia sesión con el SDK web y manda el ID token en cada request; el backend lo valida con el **Firebase Admin SDK**, que se inicializa con una **service account** del proyecto:

1. Firebase Console → Configuración del proyecto → **Cuentas de servicio** → *Generar nueva clave privada*.
2. Guardá el JSON como `firebase-service-account.json` en la raíz del repo. Nunca lo commitees.
3. `GOOGLE_APPLICATION_CREDENTIALS` apunta a ese archivo (en el `.env.example`, `./firebase-service-account.json`).
4. `FIREBASE_DATABASE_URL` es la URL de la Realtime Database de ese mismo proyecto.

El `project_id` del JSON tiene que coincidir con `NEXT_PUBLIC_FIREBASE_PROJECT_ID` del front. Si no coincide, el backend rechaza todos los tokens y nadie puede iniciar sesión.

Las reglas de la Realtime Database están en [`reglas-firebase-rtdb.json`](reglas-firebase-rtdb.json).

## Comandos

| Comando | Qué hace |
|---|---|
| `docker compose -f docker-compose.dev.yml up -d` | Levanta Postgres, Redis, Mailpit y RustFS |
| `./gradlew bootRun` | Levanta la API (con las variables del `.env` exportadas) |
| `./gradlew build` | Compila, corre los tests y arma el jar en `build/libs/` |
| `./gradlew test` | Tests. Levantan Postgres y RustFS con Testcontainers: Docker tiene que estar corriendo. El reporte de cobertura queda en `build/reports/jacoco/` |
| `./gradlew bootJar` | Sólo el jar ejecutable |

En Windows, fuera de Git Bash, usá `gradlew.bat`.

Antes de abrir un PR: `./gradlew build`.

## Estructura

```
src/main/java/com/mza_agrotours/backend/
├── controllers/     # endpoints REST, separados por espacio (Visitante, Productor, Admin…)
├── services/        # lógica de negocio
├── repositories/    # Spring Data JPA
├── entities/, enums/
├── dtos/, mappers/  # DTOs de entrada y salida, y sus mappers de MapStruct
├── security/        # filtro de Firebase, SecurityConfig, permisos
├── clients/         # integraciones HTTP (Mercado Pago, OpenWeather)
├── config/          # beans y properties (Firebase, object storage, Mercado Pago…)
├── schedules/       # tareas programadas
├── events/          # eventos de dominio
├── exceptions/      # excepciones y GlobalExceptionHandler
└── validation/, utils/
src/main/resources/
├── application*.properties   # base, dev y prod
├── db/migration/             # migraciones de Flyway
└── data/                     # catálogos iniciales (países, departamentos)
src/test/                     # tests (Testcontainers)
deploy/                       # compose, script y config de producción
docs/adr/                     # decisiones de arquitectura
scripts/                      # utilidades para regenerar los catálogos de data/
```

## Ramas y CI

- `main` es producción; `dev` es la rama de integración. Los cambios entran por PR a `dev`.
- GitHub Actions corre `./gradlew build` (compilación y tests) en cada push y PR a `main` y `dev`. SonarQube Cloud analiza el código, pero sólo informa: no bloquea el merge.
- Un push a `main` que pasa CI publica la imagen en GHCR y se deploya solo a producción.

## Deploy

Producción corre en una EC2 (contenedores con Docker Compose, Postgres en RDS, nginx adelante), deployada desde GitHub Actions. El paso a paso, la operación, el alta del Administrador Líder y los problemas comunes están en [`deploy/README.md`](deploy/README.md).

## Para contribuir

- Los cambios de esquema van **siempre** en una migración nueva de Flyway en `src/main/resources/db/migration/`, versionada con fecha y hora (`V20261102_2200__descripcion.sql`). Nunca edites una migración que ya se aplicó. Hibernate sólo valida (`ddl-auto=validate`): si una entidad no coincide con el esquema, la app no arranca.
- Las decisiones de arquitectura se registran en [`docs/adr/`](docs/adr/).
- Comentarios del código y mensajes de error van en español.
