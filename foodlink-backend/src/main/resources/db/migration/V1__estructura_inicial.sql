-- Esquema donde se instalarán los objetos de PostGIS
CREATE SCHEMA IF NOT EXISTS foodlink;

-- Si ya existe, PostgreSQL simplemente lo omite.
-- Si la base es nueva, lo instala dentro del esquema foodlink.
CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA foodlink;

CREATE SCHEMA IF NOT EXISTS seguridad;
CREATE SCHEMA IF NOT EXISTS catalogo;
CREATE SCHEMA IF NOT EXISTS donaciones;
CREATE SCHEMA IF NOT EXISTS notificaciones;
CREATE SCHEMA IF NOT EXISTS auditoria;

-- Permite encontrar funciones y tipos de PostGIS
SET search_path TO
    seguridad,
    catalogo,
    donaciones,
    notificaciones,
    auditoria,
    foodlink,
    public;
    
CREATE TABLE seguridad.roles (
    id UUID PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(80) NOT NULL,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);

CREATE TABLE seguridad.usuarios (
    id UUID PRIMARY KEY,
    username VARCHAR(60) NOT NULL,
    correo VARCHAR(160) NOT NULL,
    contrasena_hash VARCHAR(100) NOT NULL,
    nombres VARCHAR(160) NOT NULL,
    estado VARCHAR(30) NOT NULL,
    ultimo_login TIMESTAMPTZ,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE UNIQUE INDEX uk_usuarios_username_lower ON seguridad.usuarios (lower(username));
CREATE UNIQUE INDEX uk_usuarios_correo_lower ON seguridad.usuarios (lower(correo));
CREATE INDEX idx_usuarios_estado ON seguridad.usuarios (estado);

CREATE TABLE seguridad.usuarios_roles (
    usuario_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    rol_id UUID NOT NULL REFERENCES seguridad.roles(id),
    PRIMARY KEY (usuario_id, rol_id)
);

CREATE TABLE seguridad.tokens_refresco (
    id UUID PRIMARY KEY,
    usuario_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expira_en TIMESTAMPTZ NOT NULL,
    revocado_en TIMESTAMPTZ,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_tokens_refresco_usuario ON seguridad.tokens_refresco (usuario_id);
CREATE INDEX idx_tokens_refresco_vigencia ON seguridad.tokens_refresco (expira_en, revocado_en);

CREATE TABLE catalogo.categorias_alimento (
    id UUID PRIMARY KEY,
    codigo VARCHAR(40) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);

CREATE TABLE catalogo.unidades_medida (
    id UUID PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(80) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);

CREATE TABLE donaciones.publicaciones (
    id UUID PRIMARY KEY,
    donante_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    categoria_id UUID NOT NULL REFERENCES catalogo.categorias_alimento(id),
    unidad_medida_id UUID NOT NULL REFERENCES catalogo.unidades_medida(id),
    titulo VARCHAR(140) NOT NULL,
    descripcion TEXT NOT NULL,
    cantidad_total NUMERIC(12,2) NOT NULL CHECK (cantidad_total > 0),
    cantidad_disponible NUMERIC(12,2) NOT NULL CHECK (cantidad_disponible >= 0 AND cantidad_disponible <= cantidad_total),
    fecha_vencimiento TIMESTAMPTZ NOT NULL,
    estado VARCHAR(40) NOT NULL,
    imagen_url VARCHAR(500),
    direccion_recojo VARCHAR(220) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    latitud NUMERIC(10,7) NOT NULL CHECK (latitud BETWEEN -90 AND 90),
    longitud NUMERIC(10,7) NOT NULL CHECK (longitud BETWEEN -180 AND 180),
    ubicacion foodlink.geography(Point,4326) GENERATED ALWAYS AS (
        ST_SetSRID(ST_MakePoint(longitud::double precision, latitud::double precision), 4326)::geography
    ) STORED,
    motivo_moderacion VARCHAR(500),
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_publicaciones_estado ON donaciones.publicaciones (estado);
CREATE INDEX idx_publicaciones_vencimiento ON donaciones.publicaciones (fecha_vencimiento);
CREATE INDEX idx_publicaciones_categoria ON donaciones.publicaciones (categoria_id);
CREATE INDEX idx_publicaciones_donante ON donaciones.publicaciones (donante_id);
CREATE INDEX idx_publicaciones_distrito ON donaciones.publicaciones (lower(distrito));
CREATE INDEX idx_publicaciones_ubicacion_gist ON donaciones.publicaciones USING GIST (ubicacion);

CREATE TABLE donaciones.solicitudes (
    id UUID PRIMARY KEY,
    publicacion_id UUID NOT NULL REFERENCES donaciones.publicaciones(id),
    receptor_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    cantidad_solicitada NUMERIC(12,2) NOT NULL CHECK (cantidad_solicitada > 0),
    beneficiarios_estimados INTEGER NOT NULL CHECK (beneficiarios_estimados > 0),
    mensaje VARCHAR(1000),
    fecha_recojo_propuesta TIMESTAMPTZ NOT NULL,
    estado VARCHAR(30) NOT NULL,
    motivo_respuesta VARCHAR(500),
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_solicitudes_publicacion ON donaciones.solicitudes (publicacion_id);
CREATE INDEX idx_solicitudes_receptor ON donaciones.solicitudes (receptor_id);
CREATE INDEX idx_solicitudes_estado ON donaciones.solicitudes (estado);
CREATE UNIQUE INDEX uk_solicitud_activa_receptor_publicacion
    ON donaciones.solicitudes(publicacion_id, receptor_id)
    WHERE estado IN ('PENDIENTE', 'ACEPTADA');

CREATE TABLE donaciones.reservas (
    id UUID PRIMARY KEY,
    solicitud_id UUID NOT NULL UNIQUE REFERENCES donaciones.solicitudes(id),
    publicacion_id UUID NOT NULL REFERENCES donaciones.publicaciones(id),
    donante_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    receptor_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    cantidad_reservada NUMERIC(12,2) NOT NULL CHECK (cantidad_reservada > 0),
    expira_en TIMESTAMPTZ NOT NULL,
    estado VARCHAR(30) NOT NULL,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_reservas_estado_expira ON donaciones.reservas (estado, expira_en);
CREATE INDEX idx_reservas_donante ON donaciones.reservas (donante_id);
CREATE INDEX idx_reservas_receptor ON donaciones.reservas (receptor_id);

CREATE TABLE donaciones.entregas (
    id UUID PRIMARY KEY,
    reserva_id UUID NOT NULL UNIQUE REFERENCES donaciones.reservas(id),
    programada_en TIMESTAMPTZ NOT NULL,
    entregada_en TIMESTAMPTZ,
    beneficiarios_reales INTEGER CHECK (beneficiarios_reales IS NULL OR beneficiarios_reales > 0),
    estado VARCHAR(40) NOT NULL,
    confirmada_donante_en TIMESTAMPTZ,
    confirmada_receptor_en TIMESTAMPTZ,
    observacion VARCHAR(1000),
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_entregas_estado ON donaciones.entregas (estado);

CREATE TABLE notificaciones.notificaciones (
    id UUID PRIMARY KEY,
    usuario_id UUID NOT NULL REFERENCES seguridad.usuarios(id),
    tipo VARCHAR(60) NOT NULL,
    titulo VARCHAR(160) NOT NULL,
    cuerpo TEXT NOT NULL,
    canal VARCHAR(30) NOT NULL,
    leida_en TIMESTAMPTZ,
    estado VARCHAR(30) NOT NULL,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_notificaciones_usuario_fecha ON notificaciones.notificaciones (usuario_id, fecha_creacion DESC);
CREATE INDEX idx_notificaciones_no_leidas ON notificaciones.notificaciones (usuario_id) WHERE leida_en IS NULL;

CREATE TABLE auditoria.auditorias (
    id UUID PRIMARY KEY,
    actor_usuario_id UUID,
    accion VARCHAR(80) NOT NULL,
    modulo VARCHAR(60) NOT NULL,
    tipo_recurso VARCHAR(80) NOT NULL,
    recurso_id UUID,
    direccion_ip VARCHAR(80),
    user_agent VARCHAR(500),
    traza_id VARCHAR(100),
    detalles TEXT,
    version BIGINT NOT NULL DEFAULT 0,
    fecha_creacion TIMESTAMPTZ NOT NULL,
    fecha_actualizacion TIMESTAMPTZ NOT NULL
);
CREATE INDEX idx_auditorias_fecha ON auditoria.auditorias (fecha_creacion DESC);
CREATE INDEX idx_auditorias_actor ON auditoria.auditorias (actor_usuario_id);
CREATE INDEX idx_auditorias_recurso ON auditoria.auditorias (tipo_recurso, recurso_id);
CREATE INDEX idx_auditorias_traza ON auditoria.auditorias (traza_id);
