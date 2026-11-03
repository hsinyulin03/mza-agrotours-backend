create table actividad (
    calificacion_promedio float4,
    cupos_max integer not null,
    fecha_hora_baja_act timestamp(6),
    establecimiento_id uuid not null,
    estado_id uuid not null,
    id uuid not null,
    nombre varchar(80) not null,
    descripcion varchar(2000) not null,
    primary key (id)
);

create table actividad_tipo_cultivo (
    actividad_id uuid not null,
    tipo_cultivo_id uuid not null
);

create table actividad_dia (
    cupos_max integer not null,
    fecha_hora_baja timestamp(6),
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    actividad_id uuid,
    estado_actual_id uuid unique,
    id uuid not null,
    log_altas_dia_id uuid,
    primary key (id)
);

create table actividad_dia_estado (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    actividad_dia_id uuid,
    estado_id uuid not null,
    id uuid not null,
    motivo varchar(255),
    primary key (id)
);

create table actividadfaq (
    actividad_id uuid,
    id uuid not null,
    pregunta varchar(200) not null,
    respuesta varchar(200) not null,
    primary key (id)
);

create table actividad_foto (
    orden integer not null,
    actividad_id uuid,
    archivo_id uuid not null unique,
    id uuid not null,
    primary key (id)
);

create table actividad_inclusiones (
    incluye boolean not null,
    actividad_id uuid,
    id uuid not null,
    descripcion varchar(200) not null,
    primary key (id)
);

create table actividad_log_altas (
    fecha_valida_desde date,
    fecha_valida_hasta date,
    fecha_hora_alta timestamp(6),
    actividad_id uuid,
    id uuid not null,
    primary key (id)
);

create table actividad_log_altas_dia (
    hora_fin time(6),
    hora_inicio time(6),
    actividad_log_altas_id uuid,
    id uuid not null,
    dia varchar(255) check (dia in ('LUNES','MARTES','MIERCOLES','JUEVES','VIERNES','SABADO','DOMINGO')),
    primary key (id)
);

create table actividad_rango_etario (
    edad_maxima integer not null,
    edad_minima integer not null,
    es_tarifa_base boolean not null,
    precio numeric(10,2) not null,
    fecha_hora_baja timestamp(6),
    actividad_id uuid,
    id uuid not null,
    nombre varchar(40) not null,
    primary key (id)
);

create table administrador_sistemas (
    fecha_hora_alta timestamp(6),
    fecha_hora_baja timestamp(6),
    id uuid not null,
    rol_id uuid not null,
    usuario_id uuid not null,
    primary key (id)
);

create table archivo (
    id uuid not null,
    extension varchar(255) not null,
    key varchar(255) not null unique,
    nombre varchar(255) not null,
    primary key (id)
);

create table calificacion (
    puntaje integer not null,
    fecha_hora_calificacion timestamp(6) not null,
    actividad_id uuid not null,
    id uuid not null,
    resenia varchar(2000),
    primary key (id)
);

create table categoriafaq (
    id uuid not null,
    nombre varchar(255) not null check (nombre in ('GENERAL','RESERVAS','CUENTA','PRODUCTORES','PAGOS')),
    primary key (id)
);

create table clima_dpto_dia (
    fecha date not null,
    probabilidad_lluvia float(53) not null,
    temperatura_max float(53) not null,
    temperatura_med float(53) not null,
    temperatura_min float(53) not null,
    departamento_id uuid not null,
    id uuid not null,
    condicion varchar(255) not null check (condicion in ('CLEAR_SKY','FEW_CLOUDS','SCATTERED_CLOUDS','BROKEN_CLOUDS','SHOWER_RAIN','RAIN','THUNDERSTORM','SNOW','MIST')),
    primary key (id),
    unique (departamento_id, fecha)
);

create table cuenta_mercado_pago (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    fecha_hora_expiracion_token timestamp(6) not null,
    fecha_hora_ultima_renovacion timestamp(6),
    mp_user_id bigint not null,
    establecimiento_id uuid not null,
    id uuid not null,
    productor_id uuid not null,
    public_key varchar(100),
    access_token varchar(512) not null,
    refresh_token varchar(512) not null,
    primary key (id)
);

create table departamento (
    lat float(53) not null,
    lon float(53) not null,
    id uuid not null,
    fecha_baja varchar(255),
    nombre varchar(255) not null unique,
    primary key (id)
);

create table deuda_establecimiento (
    monto_deuda numeric(38,2),
    monto_total_devuelto numeric(38,2),
    fecha_creacion_deuda timestamp(6),
    establecimiento_deudor_id uuid,
    estado_actual_id uuid unique,
    id uuid not null,
    reembolso_id uuid unique,
    primary key (id)
);

create table deuda_establecimiento_estados (
    deuda_establecimiento_id uuid not null,
    estados_id uuid not null unique
);

create table deuda_establecimiento_estado (
    monto_devuelto_transaccion numeric(38,2),
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    estado_deuda_establecimiento_id uuid not null,
    id uuid not null,
    motivo varchar(255),
    primary key (id)
);

create table deuda_pago (
    fecha_hora_carga timestamp(6) not null,
    cargado_por_admin_id uuid not null,
    deuda_establecimiento_estado_id uuid not null unique,
    id uuid not null,
    pago_id uuid not null unique,
    metodo_pago_real varchar(255) not null,
    primary key (id)
);

create table duracion (
    min_desde integer not null,
    min_hasta integer,
    fecha_hora_baja timestamp(6),
    id uuid not null,
    nombre varchar(255) not null check (nombre in ('RAPIDA','MEDIA','LARGA')),
    primary key (id)
);

create table establecimiento (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    cuit varchar(11) not null,
    departamento_id uuid not null,
    estado_actual_id uuid unique,
    foto_id uuid unique,
    id uuid not null,
    telefono varchar(16) not null,
    titular_id uuid,
    email varchar(100) not null,
    nombre varchar(100) not null,
    razon_social varchar(100) not null,
    descripcion varchar(2000) not null,
    ubicacion varchar(255),
    primary key (id)
);

create table establecimiento_tipo_cultivo (
    establecimiento_id uuid not null,
    tipo_cultivo_id uuid not null
);

create table establecimiento_estado (
    fecha_fin timestamp(6),
    fecha_inicio timestamp(6),
    ejecutor_id uuid,
    establecimiento_id uuid,
    estado_id uuid not null,
    id uuid not null,
    motivo varchar(255),
    primary key (id)
);

create table estacionalidad (
    id uuid not null,
    color_muestra varchar(20) not null,
    nombre varchar(255) not null check (nombre in ('COSECHA','CRECIMIENTO','REPOSO')),
    primary key (id)
);

create table estacionalidad_mes (
    estacionalidad_id uuid not null,
    id uuid not null,
    tipo_cultivo_id uuid,
    mes varchar(255) not null check (mes in ('ENERO','FEBRERO','MARZO','ABRIL','MAYO','JUNIO','JULIO','AGOSTO','SEPTIEMBRE','OCTUBRE','NOVIEMBRE','DICIEMBRE')),
    primary key (id)
);

create table estado_actividad (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('BORRADOR','PUBLICADO','DADO_DE_BAJA')),
    primary key (id)
);

create table estado_actividad_dia (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('ACTIVA','CANCELADA','FINALIZADA','REPROGRAMADA')),
    primary key (id)
);

create table estado_deuda_establecimiento (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    id uuid not null,
    nombre varchar(255) not null check (nombre in ('SIN_DEVOLVER','DEVOLUCION_TOTAL','DEVOLUCION_PARCIAL','ACUERDO_MEDIO')),
    primary key (id)
);

create table estado_establecimiento (
    fecha_alta date,
    fecha_baja date,
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('ACTIVO','SUSPENDIDO','DADO_DE_BAJA')),
    primary key (id)
);

create table estado_incidencia (
    id uuid not null,
    nombre varchar(255) not null check (nombre in ('REPORTADA','EN_REVISION','RESUELTA','DESESTIMADA')),
    primary key (id)
);

create table estado_notificacion_token (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('PENDIENTE','ENVIADA','ERROR')),
    primary key (id)
);

create table estado_pago (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    id uuid not null,
    nombre varchar(255) not null check (nombre in ('PENDIENTE','APROBADO','RECHAZADO','REEMBOLSADO')),
    primary key (id)
);

create table estado_productor (
    fecha_hora_baja timestamp(6),
    id uuid not null,
    nombre varchar(255) check (nombre in ('ACTIVO','BAJA','LICENCIA')),
    primary key (id)
);

create table estado_reembolso (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    id uuid not null,
    nombre varchar(255) not null check (nombre in ('EN_PROCESO','PEDIDO','IMPAGO','REEMBOLSADO_PRODUCTOR','REEMBOLSADO_SISTEMA')),
    primary key (id)
);

create table estado_reserva (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('PENDIENTE','EXPIRADA','PAGADA','CANCELADA_CON_REEMBOLSO','CANCELADA_SIN_REEMBOLSO','CANCELADA_REEMBOLSO_PENDIENTE','REEMBOLSO_NO_CONCILIACION','FINALIZADA')),
    primary key (id)
);

create table estado_solicitud_establecimiento (
    fecha_hora_baja timestamp(6),
    id uuid not null,
    nombre varchar(255) check (nombre in ('VALIDADA','RECHAZADA','PENDIENTE')),
    primary key (id)
);

create table faq (
    fecha_hora_baja timestamp(6),
    categoria_faq_id uuid not null,
    id uuid not null,
    pregunta varchar(160) not null,
    respuesta varchar(700) not null,
    primary key (id)
);

create table grupo_permiso_permiso (
    grupo_permiso_id uuid not null,
    permiso_id uuid not null
);

create table grupo_permiso (
    id uuid not null,
    tipo_permiso_id uuid not null,
    descripcion varchar(255) not null,
    icono varchar(255) not null,
    nombre varchar(255) not null,
    primary key (id)
);

create table incidencia (
    fecha_hora_fin timestamp(6),
    fecha_hora_incio timestamp(6),
    estado_actual_id uuid unique,
    id uuid not null,
    usuario_id uuid not null,
    titulo varchar(50) not null,
    descripcion varchar(1000) not null,
    primary key (id)
);

create table incidencia_estado (
    fecha_hora_fin timestamp(6),
    fecha_hora_incio timestamp(6),
    estado_id uuid not null,
    id uuid not null,
    incidencia_id uuid,
    motivo varchar(2000) not null,
    primary key (id)
);

create table informacion_nutricional (
    unidad varchar(10) not null check (unidad in ('KCAL','GRAMOS','MILIGRAMOS','MICROGRAMOS','PORCENTAJE')),
    id uuid not null,
    tipo_cultivo_id uuid,
    valor varchar(30) not null,
    nombre varchar(80) not null,
    primary key (id)
);

create table ingrediente (
    id uuid not null,
    receta_id uuid,
    nombreycantidad varchar(100) not null,
    primary key (id)
);

create table notificacion (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_lectura timestamp(6),
    destinatario_id uuid not null,
    establecimiento_id uuid,
    id uuid not null,
    scope_notificacion_id uuid not null,
    tipo_notificacion_id uuid not null,
    mensaje varchar(1000) not null,
    titulo varchar(255) not null,
    url_link varchar(255),
    primary key (id)
);

create table notificacion_token (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    estado_notificacion_id uuid not null,
    id uuid not null,
    notificacion_id uuid not null,
    token_notificacion_id uuid not null,
    primary key (id)
);

create table outbox (
    reintentos integer not null,
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_proximo_intento timestamp(6) not null,
    id uuid not null,
    entidad_id varchar(255) not null,
    estado varchar(255) not null check (estado in ('PENDIENTE','EXITOSO','FALLIDO')),
    operacion varchar(255) not null check (operacion in ('ELIMINAR_USUARIO','AGREGAR_MIEMBRO_ESTABLECIMIENTO','QUITAR_MIEMBRO_ESTABLECIMIENTO','QUITAR_ESTABLECIMIENTO','QUITAR_USUARIO_CHAT','QUITAR_ACTIVIDAD_CHAT')),
    primary key (id)
);

create table pago (
    monto_total numeric(38,2) not null,
    fecha_hora_pago timestamp(6) not null,
    cuenta_mercado_pago_id uuid,
    estado_actual_id uuid unique,
    id uuid not null,
    id_checkout_externo varchar(255),
    id_transaccion_externa varchar(255),
    metodo_pago varchar(255) not null check (metodo_pago in ('MANUAL','MERCADO_PAGO')),
    primary key (id)
);

create table pago_estado (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6) not null,
    estado_pago_id uuid not null,
    id uuid not null,
    pago_id uuid,
    primary key (id)
);

create table pais (
    fecha_baja date,
    id uuid not null,
    iso2 varchar(255) not null unique,
    nombre varchar(255) not null unique,
    primary key (id)
);

create table parametros (
    cantidad_calificaciones_ficticias integer,
    dias_impago_reserva integer,
    dias_max_crear_actividad integer,
    dias_min_reembolso integer,
    porcentaje_comision numeric(5,4),
    puntaje_calificacion_ficticia float(53),
    ttl_reserva integer,
    usar_calificacion_global_como_puntaje boolean,
    id uuid not null,
    primary key (id)
);

create table paso (
    numero integer not null,
    id uuid not null,
    receta_id uuid,
    descripcion varchar(200) not null,
    primary key (id)
);

create table permiso (
    id uuid not null,
    tipo_permiso_id uuid not null,
    codigo varchar(255) not null unique check (codigo in ('GESTIONAR_ADMIN','LEER_ADMIN','LEER_ROLES_ADMIN','LEER_ESTABLECIMIENTO','GESTIONAR_ESTABLECIMIENTO','LEER_CULTIVOS','GESTIONAR_CULTIVOS','LEER_RECETAS','GESTIONAR_RECETAS','GESTIONAR_PRODUCTOR','LEER_PRODUCTOR','LEER_ROLES_PRODUCTOR','GESTIONAR_ACTIVIDAD','GESTIONAR_REEMBOLSOS_PENDIENTES','LEER_SOLICITUD_ESTABLECIMIENTO','GESTIONAR_SOLICITUD_ESTABLECIMIENTO','GESTIONAR_FAQ','LEER_INCIDENCIAS','GESTIONAR_INCIDENCIAS','LEER_REEMBOLSOS','GESTIONAR_REEMBOLSOS','LEER_DEUDAS','GESTIONAR_DEUDAS','LEER_PARAMETROS','GESTIONAR_PARAMETROS')),
    descripcion varchar(255) not null,
    nombre varchar(255) not null,
    primary key (id)
);

create table productor (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    establecimiento_id uuid not null,
    estado_actual_id uuid not null,
    id uuid not null,
    rol_id uuid not null,
    usuario_id uuid not null,
    primary key (id)
);

create table productor_estado (
    fecha_hora_fin timestamp(6),
    fecha_hora_fin_prevista timestamp(6),
    fecha_hora_inicio timestamp(6) not null,
    estado_productor_id uuid,
    id uuid not null,
    productor_id uuid,
    motivo varchar(255) not null,
    primary key (id)
);

create table receta (
    porciones integer not null,
    tiempo_mins_aprox integer not null,
    fecha_hora_baja timestamp(6),
    duracion_id uuid not null,
    foto_id uuid unique,
    id uuid not null,
    nombre varchar(100) not null,
    descripcion varchar(500) not null,
    dificultad varchar(255) not null check (dificultad in ('FACIL','MEDIA','DIFICIL')),
    primary key (id)
);

create table reembolso (
    monto_reembolso numeric(38,2),
    fecha_hora_pedido timestamp(6),
    fecha_hora_reembolso timestamp(6),
    estado_actual_id uuid unique,
    id uuid not null,
    reserva_id uuid not null unique,
    id_reembolso_externo varchar(255),
    primary key (id)
);

create table reembolso_estado (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6) not null,
    estado_reembolso_id uuid not null,
    id uuid not null,
    reembolso_id uuid,
    primary key (id)
);

create table reembolso_sistema_pago (
    fecha_hora_carga timestamp(6) not null,
    cargado_por_admin_id uuid not null,
    id uuid not null,
    pago_id uuid not null unique,
    reembolso_id uuid not null unique,
    metodo_pago_real varchar(255) not null,
    primary key (id)
);

create table reserva (
    sub_total_comision_propia numeric(38,2),
    sub_total_comision_transaccion numeric(38,2),
    sub_total_productor numeric(38,2),
    total_reserva numeric(38,2) not null,
    fecha_hora_expiracion timestamp(6),
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6) not null,
    fecha_hora_recordatorio timestamp(6),
    actividad_dia_id uuid not null,
    actividad_id uuid not null,
    calificacion_id uuid unique,
    estado_actual_id uuid unique,
    id uuid not null,
    pago_id uuid unique,
    visitante_id uuid not null,
    primary key (id)
);

create table reserva_detalle (
    fecha_nacimiento date not null,
    renglon integer not null,
    subtotal numeric(38,2) not null,
    actividad_rango_etario_id uuid not null,
    id uuid not null,
    reserva_id uuid not null,
    tipo_identificacion_id uuid not null,
    identificacion varchar(255) not null,
    nombre varchar(255) not null,
    primary key (id)
);

create table reserva_estado (
    fecha_hora_fin timestamp(6),
    fecha_hora_inicio timestamp(6),
    estado_reserva_id uuid not null,
    id uuid not null,
    reserva_id uuid,
    primary key (id)
);

create table rol (
    es_protegido boolean not null,
    fecha_hora_baja timestamp(6),
    establecimiento_id uuid,
    id uuid not null,
    tipo_permiso_id uuid not null,
    descripcion varchar(255) not null,
    nombre varchar(255) not null,
    primary key (id)
);

create table rol_permiso (
    permiso_id uuid not null,
    rol_id uuid not null
);

create table scope_notificacion (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('VISITANTE','ESTABLECIMIENTO','ADMINISTRADOR')),
    primary key (id)
);

create table solicitud_establecimiento (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    cuit varchar(11) not null,
    departamento_id uuid not null,
    establecimiento_creado_id uuid unique,
    estado_actual_id uuid unique,
    id uuid not null,
    telefono varchar(16) not null,
    usuario_id uuid not null,
    email varchar(100) not null,
    nombre_establecimiento varchar(100) not null,
    razon_social varchar(100) not null,
    domicilio_legal varchar(200) not null,
    descripcion_establecimiento varchar(2000) not null,
    primary key (id)
);

create table solicitud_establecimiento_pruebas (
    pruebas_id uuid not null unique,
    solicitud_establecimiento_id uuid not null
);

create table solicitud_establecimiento_estado (
    fecha_hora_revision timestamp(6) not null,
    estado_solicitud_establecimiento_id uuid not null,
    id uuid not null,
    revisor_id uuid,
    solicitud_establecimiento_id uuid,
    razon_revision varchar(255),
    primary key (id)
);

create table tipo_cultivo_beneficios (
    tipo_cultivo_id uuid not null,
    beneficio varchar(100)
);

create table tipo_cultivo_receta (
    receta_id uuid not null,
    tipo_cultivo_id uuid not null
);

create table tipo_cultivo (
    fecha_hora_baja timestamp(6),
    foto_id uuid unique,
    id uuid not null,
    porcion_referencia varchar(30) not null,
    nombre varchar(60) not null,
    descripcion varchar(500) not null,
    primary key (id)
);

create table tipo_identificacion (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('DNI','PASAPORTE','OTRO')),
    primary key (id)
);

create table tipo_notificacion (
    id uuid not null,
    scope_notificacion_id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('SOLICITUD_ESTABLECIMIENTO_CREADA','SOLICITUD_ESTABLECIMIENTO_RECHAZADA','SOLICITUD_ESTABLECIMIENTO_APROBADA','SOLICITUD_ESTABLECIMIENTO_POR_REVISAR','PRODUCTOR_AGREGADO','RESERVA_INICIADA','RESERVA_PAGADA','RESERVA_EXPIRADA','RESERVA_CANCELADA_SIN_REEMBOLSO','RESERVA_CANCELADA_REEMBOLSO_EN_PROCESO','RESERVA_CANCELADA_CON_REEMBOLSO','REEMBOLSO_REALIZADO','REEMBOLSO_NO_AUTOMATICO','RESERVA_CANCELADA_POR_BAJA_ACTIVIDAD','RESERVA_CANCELADA_POR_DIA_CANCELADO','RESERVA_CANCELADA_POR_DIA_CANCELADO_REEMBOLSO','RESERVA_REPROGRAMADA','RESERVA_REEMBOLSADA_PAGO_NO_VALIDO','REEMBOLSO_A_CARGO_AGROTOURS','RECORDATORIO_RESERVA','VALORAR_ACTIVIDAD','RESERVA_CONFIRMADA_PRODUCTOR','RESERVA_CANCELADA_PRODUCTOR','RESERVA_CANCELADA_REEMBOLSO_PRODUCTOR','REEMBOLSO_REALIZADO_PRODUCTOR','REEMBOLSO_PENDIENTE_PRODUCTOR','REEMBOLSO_IMPAGO_PRODUCTOR','REEMBOLSO_SISTEMA_PRODUCTOR','REEMBOLSO_IMPAGO_ADMIN','DEUDA_DEVOLUCION_PARCIAL_PRODUCTOR','DEUDA_DEVOLUCION_TOTAL_PRODUCTOR','DEUDA_ACUERDO_MEDIO_PRODUCTOR')),
    primary key (id)
);

create table tipo_permiso (
    id uuid not null,
    nombre varchar(255) not null unique check (nombre in ('ADMIN','VISITANTE','PRODUCTOR')),
    primary key (id)
);

create table token_notificacion (
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    fecha_hora_ultimo_uso timestamp(6),
    id uuid not null,
    usuario_id uuid not null,
    token varchar(512) not null unique,
    primary key (id)
);

create table usuario (
    fecha_nacimiento date not null,
    fecha_hora_alta timestamp(6) not null,
    fecha_hora_baja timestamp(6),
    id uuid not null,
    tipo_identificacion_id uuid not null,
    email varchar(255) not null,
    firebaseuid varchar(255) not null unique,
    identificacion varchar(255) not null,
    nombre varchar(255) not null,
    telefono varchar(255) not null,
    primary key (id)
);

create table visitante (
    id uuid not null,
    pais_id uuid not null,
    usuario_id uuid not null unique,
    primary key (id)
);

alter table if exists actividad 
   add constraint FKbpicb4c6j3xok4ll8ep9wmxts 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists actividad 
   add constraint FK43toxhvpyultmy7jom05uvkr9 
   foreign key (estado_id) 
   references estado_actividad;

alter table if exists actividad_tipo_cultivo 
   add constraint FK1kypo3el9crsueq4p8xwhauiv 
   foreign key (tipo_cultivo_id) 
   references tipo_cultivo;

alter table if exists actividad_tipo_cultivo 
   add constraint FK9177yq4jj2vna8deunakdjjs3 
   foreign key (actividad_id) 
   references actividad;

alter table if exists actividad_dia 
   add constraint FKq65kuf412dbxd6t5xytc5nku6 
   foreign key (estado_actual_id) 
   references actividad_dia_estado;

alter table if exists actividad_dia 
   add constraint FK9i44e6qoqgv68gvy8pkxw2m6l 
   foreign key (log_altas_dia_id) 
   references actividad_log_altas_dia;

alter table if exists actividad_dia 
   add constraint FKo39587apai5kasbe8mdk83mnl 
   foreign key (actividad_id) 
   references actividad;

alter table if exists actividad_dia_estado 
   add constraint FKqexy3dsgidg7d21fhdfg1syvm 
   foreign key (estado_id) 
   references estado_actividad_dia;

alter table if exists actividad_dia_estado 
   add constraint FKlrxxgm2r4qkqufdam9n6s5hos 
   foreign key (actividad_dia_id) 
   references actividad_dia;

alter table if exists actividadfaq 
   add constraint FKlg4sra0pxoletics026vmtukn 
   foreign key (actividad_id) 
   references actividad;

alter table if exists actividad_foto 
   add constraint FKo5nffdmfljvankyv19fmh94o6 
   foreign key (archivo_id) 
   references archivo;

alter table if exists actividad_foto 
   add constraint FK9nwhth5aom20648tyktlyk42o 
   foreign key (actividad_id) 
   references actividad;

alter table if exists actividad_inclusiones 
   add constraint FKp4582jhri67k9k5yt82p8q81 
   foreign key (actividad_id) 
   references actividad;

alter table if exists actividad_log_altas 
   add constraint FKalwvfx90momvlpyknvt2gd74y 
   foreign key (actividad_id) 
   references actividad;

alter table if exists actividad_log_altas_dia 
   add constraint FKmgwkwg463tc259qvrruotsg3y 
   foreign key (actividad_log_altas_id) 
   references actividad_log_altas;

alter table if exists actividad_rango_etario 
   add constraint FKb0655c7ph89whjjmqp9jg829i 
   foreign key (actividad_id) 
   references actividad;

alter table if exists administrador_sistemas 
   add constraint FKbl5bgcxbpavybf39irxasf2oy 
   foreign key (rol_id) 
   references rol;

alter table if exists administrador_sistemas 
   add constraint FKfrrf0eo5aefe7a9y9rdsk4arc 
   foreign key (usuario_id) 
   references usuario;

alter table if exists calificacion 
   add constraint FK4cwhpqtwuo90wbof5xape41ys 
   foreign key (actividad_id) 
   references actividad;

alter table if exists clima_dpto_dia 
   add constraint FKtdwyq9ylhojqixddmn76jp1id 
   foreign key (departamento_id) 
   references departamento;

alter table if exists cuenta_mercado_pago 
   add constraint FKka7ri3a1m7j5s3lfkj157vwq0 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists cuenta_mercado_pago 
   add constraint FKdgolpktvhc9ouy78sliteyods 
   foreign key (productor_id) 
   references productor;

alter table if exists deuda_establecimiento 
   add constraint FK158koqvsjoploqb57730fuo6n 
   foreign key (establecimiento_deudor_id) 
   references establecimiento;

alter table if exists deuda_establecimiento 
   add constraint FKq5ln8qjuo1ajheb29g2kruo2g 
   foreign key (estado_actual_id) 
   references deuda_establecimiento_estado;

alter table if exists deuda_establecimiento 
   add constraint FKh8sstr07b1rqfrde0aclvkvcd 
   foreign key (reembolso_id) 
   references reembolso;

alter table if exists deuda_establecimiento_estados 
   add constraint FKjwe0dwou94lg3sqb13pne8jvk 
   foreign key (estados_id) 
   references deuda_establecimiento_estado;

alter table if exists deuda_establecimiento_estados 
   add constraint FK4t2y3b9gyd93s3jdo4qapmot9 
   foreign key (deuda_establecimiento_id) 
   references deuda_establecimiento;

alter table if exists deuda_establecimiento_estado 
   add constraint FK19x5sdqlj2vspvc737dlsxs93 
   foreign key (estado_deuda_establecimiento_id) 
   references estado_deuda_establecimiento;

alter table if exists deuda_pago 
   add constraint FKdq6nb5okuc7h0pw3hj36apxqq 
   foreign key (cargado_por_admin_id) 
   references administrador_sistemas;

alter table if exists deuda_pago 
   add constraint FKb15ibqbr22ssxc7wjwuiaalel 
   foreign key (deuda_establecimiento_estado_id) 
   references deuda_establecimiento_estado;

alter table if exists deuda_pago 
   add constraint FK3mpxtei4x8da7aw3jpbm0f27w 
   foreign key (pago_id) 
   references pago;

alter table if exists establecimiento 
   add constraint FKp2ys7uufbq5k95lk5at47hq3t 
   foreign key (departamento_id) 
   references departamento;

alter table if exists establecimiento 
   add constraint FKs3oa286j6s9x661m2qqabglec 
   foreign key (estado_actual_id) 
   references establecimiento_estado;

alter table if exists establecimiento 
   add constraint FKalpq6ct0fdk44522fl0g018fm 
   foreign key (foto_id) 
   references archivo;

alter table if exists establecimiento 
   add constraint FK6q5fwuc9hlhvgd5p5w1e31sj 
   foreign key (titular_id) 
   references productor;

alter table if exists establecimiento_tipo_cultivo 
   add constraint FKokk10te00sthy2s7k0oaj9lpw 
   foreign key (tipo_cultivo_id) 
   references tipo_cultivo;

alter table if exists establecimiento_tipo_cultivo 
   add constraint FK64n2rhup57einh70f56xpanlh 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists establecimiento_estado 
   add constraint FKabv207reonx4nruy4ju0icgo8 
   foreign key (ejecutor_id) 
   references administrador_sistemas;

alter table if exists establecimiento_estado 
   add constraint FK7pg7nt36sie98ps4qgyvdr4k2 
   foreign key (estado_id) 
   references estado_establecimiento;

alter table if exists establecimiento_estado 
   add constraint FKcl6kn2o5dd2vxwgj79pyy5lgn 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists estacionalidad_mes 
   add constraint FK7dbqkmpkisr2571rumi1vdu3s 
   foreign key (estacionalidad_id) 
   references estacionalidad;

alter table if exists estacionalidad_mes 
   add constraint FKc44ol6ob6ed9uyh1842l5ymij 
   foreign key (tipo_cultivo_id) 
   references tipo_cultivo;

alter table if exists faq 
   add constraint FKkffps1bwk9rgunkogs0weq6ej 
   foreign key (categoria_faq_id) 
   references categoriafaq;

alter table if exists grupo_permiso_permiso 
   add constraint FK24jpn45w5vhlq1vbim81f4bu 
   foreign key (permiso_id) 
   references permiso;

alter table if exists grupo_permiso_permiso 
   add constraint FK50r4a930d39goh4m0quh8vack 
   foreign key (grupo_permiso_id) 
   references grupo_permiso;

alter table if exists grupo_permiso 
   add constraint FKiqlykqnny91gxtdhioxwqwn1j 
   foreign key (tipo_permiso_id) 
   references tipo_permiso;

alter table if exists incidencia 
   add constraint FKrvg8o2itis9q32lu74penhwm9 
   foreign key (estado_actual_id) 
   references incidencia_estado;

alter table if exists incidencia 
   add constraint FK42otwsjmdf2022a03c68k3lgg 
   foreign key (usuario_id) 
   references usuario;

alter table if exists incidencia_estado 
   add constraint FK13kk3wdi6u5ce4hl2it0pp6aj 
   foreign key (estado_id) 
   references estado_incidencia;

alter table if exists incidencia_estado 
   add constraint FKhwjolpfek1fj5m3tstf7yaiut 
   foreign key (incidencia_id) 
   references incidencia;

alter table if exists informacion_nutricional 
   add constraint FKekp5qftl9ar2eo4hani6vi6kx 
   foreign key (tipo_cultivo_id) 
   references tipo_cultivo;

alter table if exists ingrediente 
   add constraint FK7o3bycckbp53t53tl84lsu9n8 
   foreign key (receta_id) 
   references receta;

alter table if exists notificacion 
   add constraint FK3eppgba9ib6g4yj0jp8y674rt 
   foreign key (destinatario_id) 
   references usuario;

alter table if exists notificacion 
   add constraint FK7t24asyxds3l4cb1rykqoicqh 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists notificacion 
   add constraint FKdt39h7pdr16vyhrtheqcp1bb3 
   foreign key (scope_notificacion_id) 
   references scope_notificacion;

alter table if exists notificacion 
   add constraint FKnlsy6ew5eemuonckuwdp41vaa 
   foreign key (tipo_notificacion_id) 
   references tipo_notificacion;

alter table if exists notificacion_token 
   add constraint FKgfvtmvmll38948vvdvsegwpyl 
   foreign key (estado_notificacion_id) 
   references estado_notificacion_token;

alter table if exists notificacion_token 
   add constraint FKpx8notpv6132lcyfrwcjnqx9j 
   foreign key (notificacion_id) 
   references notificacion;

alter table if exists notificacion_token 
   add constraint FKkp1bddjd9ar8e3hjq2nsaisw2 
   foreign key (token_notificacion_id) 
   references token_notificacion;

alter table if exists pago 
   add constraint FK2rh1hcvwtl93pj27898hgw010 
   foreign key (cuenta_mercado_pago_id) 
   references cuenta_mercado_pago;

alter table if exists pago 
   add constraint FKse17mt0rhg5h93ejuci5012x9 
   foreign key (estado_actual_id) 
   references pago_estado;

alter table if exists pago_estado 
   add constraint FKalvv6t81aid814p8kx60w865u 
   foreign key (estado_pago_id) 
   references estado_pago;

alter table if exists pago_estado 
   add constraint FKavo0dvt4ijpe6uyngo5fmhtuc 
   foreign key (pago_id) 
   references pago;

alter table if exists paso 
   add constraint FKmm2234h6enp66ejnypt4b94fc 
   foreign key (receta_id) 
   references receta;

alter table if exists permiso 
   add constraint FKfdlyp2l69okmlmfadqv3am0iy 
   foreign key (tipo_permiso_id) 
   references tipo_permiso;

alter table if exists productor 
   add constraint FKc26y11slbf5jy1mai0crukj4f 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists productor 
   add constraint FKdejc21tvl1cf6ibcpgrghjcn9 
   foreign key (estado_actual_id) 
   references estado_productor;

alter table if exists productor 
   add constraint FKd9bxeggk1o5taib8jdcb2xogk 
   foreign key (rol_id) 
   references rol;

alter table if exists productor 
   add constraint FKg46ac2lib47tf73c322m4vseh 
   foreign key (usuario_id) 
   references usuario;

alter table if exists productor_estado 
   add constraint FKe9th10ut89g2uoc0hopdbgkqs 
   foreign key (estado_productor_id) 
   references estado_productor;

alter table if exists productor_estado 
   add constraint FKi60wxg16rktl7b9ab4boct1bb 
   foreign key (productor_id) 
   references productor;

alter table if exists receta 
   add constraint FK6lgda3g7owdi6qntq1wum3mjv 
   foreign key (duracion_id) 
   references duracion;

alter table if exists receta 
   add constraint FK3arurr112fje68dojywqch1ql 
   foreign key (foto_id) 
   references archivo;

alter table if exists reembolso 
   add constraint FKj4h4y8p0r4kyq8bjlq1cdrujf 
   foreign key (estado_actual_id) 
   references reembolso_estado;

alter table if exists reembolso 
   add constraint FKj0o549tfwjy78l73vp9fj6m25 
   foreign key (reserva_id) 
   references reserva;

alter table if exists reembolso_estado 
   add constraint FKhcvsllj355ypt329j3604qpr8 
   foreign key (estado_reembolso_id) 
   references estado_reembolso;

alter table if exists reembolso_estado 
   add constraint FKolnqwi3ga8cwgdrdfsmryys8i 
   foreign key (reembolso_id) 
   references reembolso;

alter table if exists reembolso_sistema_pago 
   add constraint FK4b8fx434b6c3iqctdbeayfdwd 
   foreign key (cargado_por_admin_id) 
   references administrador_sistemas;

alter table if exists reembolso_sistema_pago 
   add constraint FK8kg63sdit4hka12che3akduxx 
   foreign key (pago_id) 
   references pago;

alter table if exists reembolso_sistema_pago 
   add constraint FKbnv4lgg53g1odpnxcccp047m4 
   foreign key (reembolso_id) 
   references reembolso;

alter table if exists reserva 
   add constraint FKnldy4amxkkptwno1saohc0sgo 
   foreign key (actividad_id) 
   references actividad;

alter table if exists reserva 
   add constraint FK9koj16300ci1fnoup98cxla3n 
   foreign key (actividad_dia_id) 
   references actividad_dia;

alter table if exists reserva 
   add constraint FKgjibth5knyliedyn7bqn9ac58 
   foreign key (calificacion_id) 
   references calificacion;

alter table if exists reserva 
   add constraint FK21l4xvjvsiiks7f3p53v8x1ym 
   foreign key (estado_actual_id) 
   references reserva_estado;

alter table if exists reserva 
   add constraint FKo9jt3kmlktub09lc3y4kaii3v 
   foreign key (pago_id) 
   references pago;

alter table if exists reserva 
   add constraint FK964oiw1s3aimpga2v79gny9j3 
   foreign key (visitante_id) 
   references visitante;

alter table if exists reserva_detalle 
   add constraint FK430ycsa05ovwrbyamcuo5u2h8 
   foreign key (actividad_rango_etario_id) 
   references actividad_rango_etario;

alter table if exists reserva_detalle 
   add constraint FKfe2avdc9p5qkkhg4cx44ht22m 
   foreign key (tipo_identificacion_id) 
   references tipo_identificacion;

alter table if exists reserva_detalle 
   add constraint FKb6gm0lixopapnulnb2w1pd2e2 
   foreign key (reserva_id) 
   references reserva;

alter table if exists reserva_estado 
   add constraint FKhca8upakx8ylg8w4yito8dt43 
   foreign key (estado_reserva_id) 
   references estado_reserva;

alter table if exists reserva_estado 
   add constraint FK85yimpjpohu2wqy4xvx0mybxj 
   foreign key (reserva_id) 
   references reserva;

alter table if exists rol 
   add constraint FKjyeiajludcmr46gn8c3458uxu 
   foreign key (establecimiento_id) 
   references establecimiento;

alter table if exists rol 
   add constraint FK93poh15k8qpt3p1wx7xvo8pmc 
   foreign key (tipo_permiso_id) 
   references tipo_permiso;

alter table if exists rol_permiso 
   add constraint FKfyao8wd0o5tsyem1w55s3141k 
   foreign key (permiso_id) 
   references permiso;

alter table if exists rol_permiso 
   add constraint FK6o522368i97la9m9cqn0gul2e 
   foreign key (rol_id) 
   references rol;

alter table if exists solicitud_establecimiento 
   add constraint FKmn69mk1gcfb7xr4hn40hr0bj9 
   foreign key (departamento_id) 
   references departamento;

alter table if exists solicitud_establecimiento 
   add constraint FKruoex2f98qn2lf7a7jrx7uu8c 
   foreign key (establecimiento_creado_id) 
   references establecimiento;

alter table if exists solicitud_establecimiento 
   add constraint FK6fsrgccvifnatnhj6v3jpqnyt 
   foreign key (estado_actual_id) 
   references solicitud_establecimiento_estado;

alter table if exists solicitud_establecimiento 
   add constraint FK340799lcpgtv2s8a8nm0g806v 
   foreign key (usuario_id) 
   references usuario;

alter table if exists solicitud_establecimiento_pruebas 
   add constraint FKqc3hlnf8lfcgkspwxp2fkxb3k 
   foreign key (pruebas_id) 
   references archivo;

alter table if exists solicitud_establecimiento_pruebas 
   add constraint FKedvpq8hpcq9shxwh7ip84oaeg 
   foreign key (solicitud_establecimiento_id) 
   references solicitud_establecimiento;

alter table if exists solicitud_establecimiento_estado 
   add constraint FKaegv5hu25ke5x8nr46rid0m9w 
   foreign key (estado_solicitud_establecimiento_id) 
   references estado_solicitud_establecimiento;

alter table if exists solicitud_establecimiento_estado 
   add constraint FKf1yq90k05ait4rmc7ae7nb2ph 
   foreign key (revisor_id) 
   references administrador_sistemas;

alter table if exists solicitud_establecimiento_estado 
   add constraint FKbh15hyq76q2xq3n5gpcnckuj7 
   foreign key (solicitud_establecimiento_id) 
   references solicitud_establecimiento;

alter table if exists tipo_cultivo_beneficios 
   add constraint FKta0tg8b0fbymsmn60gigxagk3 
   foreign key (tipo_cultivo_id) 
   references tipo_cultivo;

alter table if exists tipo_cultivo_receta 
   add constraint FKsk1vdspwb0uylkqq9b299v9l5 
   foreign key (receta_id) 
   references receta;

alter table if exists tipo_cultivo_receta 
   add constraint FKlpu6k92wlw4ti5s0jblmxe8tr 
   foreign key (tipo_cultivo_id) 
   references tipo_cultivo;

alter table if exists tipo_cultivo 
   add constraint FKml7w24tjpjypvbkwdkynvst3u 
   foreign key (foto_id) 
   references archivo;

alter table if exists tipo_notificacion 
   add constraint FK5rjk5ovd9leyuarilxdmoy4y7 
   foreign key (scope_notificacion_id) 
   references scope_notificacion;

alter table if exists token_notificacion 
   add constraint FKbpaji3jdu5x5hep265y8koj1j 
   foreign key (usuario_id) 
   references usuario;

alter table if exists usuario 
   add constraint FKigmmpmww73h88p1hutybohtum 
   foreign key (tipo_identificacion_id) 
   references tipo_identificacion;

alter table if exists visitante 
   add constraint FKecxhi35hj1p6cbmf7t37693up 
   foreign key (pais_id) 
   references pais;

alter table if exists visitante 
   add constraint FKc2uk0xiq9fnprtwlir3es4dtn 
   foreign key (usuario_id) 
   references usuario;
