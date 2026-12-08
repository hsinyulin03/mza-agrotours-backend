CREATE UNIQUE INDEX ux_usuario_email_vigente
    ON usuario (lower(email))
    WHERE fecha_hora_baja IS NULL;

CREATE UNIQUE INDEX ux_establecimiento_cuit_vigente
    ON establecimiento (cuit)
    WHERE fecha_hora_baja IS NULL;

CREATE UNIQUE INDEX ux_tipo_cultivo_nombre_vigente
    ON tipo_cultivo (lower(nombre))
    WHERE fecha_hora_baja IS NULL;

CREATE UNIQUE INDEX ux_receta_nombre_vigente
    ON receta (lower(nombre))
    WHERE fecha_hora_baja IS NULL;

CREATE UNIQUE INDEX ux_administrador_sistemas_usuario_vigente
    ON administrador_sistemas (usuario_id)
    WHERE fecha_hora_baja IS NULL;

CREATE UNIQUE INDEX ux_productor_usuario_establecimiento_vigente
    ON productor (usuario_id, establecimiento_id)
    WHERE fecha_hora_baja IS NULL;
