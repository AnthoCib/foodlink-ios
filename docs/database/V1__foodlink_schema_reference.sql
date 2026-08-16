-- ============================================================================
-- FOODLINK - RED DE DONACIÓN INTELIGENTE DE ALIMENTOS
-- Script inicial para PostgreSQL 16 + PostGIS
-- Pensado para ejecutarse como migración Flyway:
-- V1__foodlink_schema.sql
--
-- Requisitos:
--   PostgreSQL 14+
--   PostGIS
--
-- Importante:
--   Este script crea el esquema "foodlink".
--   En Spring Boot configure:
--   spring.jpa.properties.hibernate.default_schema=foodlink
-- ============================================================================

BEGIN;

-- ============================================================================
-- 1. EXTENSIONES Y ESQUEMA
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE SCHEMA IF NOT EXISTS foodlink;
SET search_path TO foodlink, public;

-- ============================================================================
-- 2. SECUENCIAS PARA CÓDIGOS DE NEGOCIO
-- ============================================================================

CREATE SEQUENCE seq_codigo_usuario START 1;
CREATE SEQUENCE seq_codigo_organizacion START 1;
CREATE SEQUENCE seq_codigo_publicacion START 1;
CREATE SEQUENCE seq_codigo_solicitud START 1;
CREATE SEQUENCE seq_codigo_reserva START 1;
CREATE SEQUENCE seq_codigo_entrega START 1;
CREATE SEQUENCE seq_codigo_incidencia START 1;

-- ============================================================================
-- 3. TABLAS DE SEGURIDAD Y USUARIOS
-- ============================================================================

CREATE TABLE roles (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo              VARCHAR(30) NOT NULL UNIQUE,
    nombre              VARCHAR(80) NOT NULL,
    descripcion         VARCHAR(250),
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE usuarios (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_usuario      VARCHAR(20) NOT NULL UNIQUE
                        DEFAULT ('USR-' || LPAD(nextval('seq_codigo_usuario')::TEXT, 8, '0')),
    nombres             VARCHAR(100) NOT NULL,
    apellidos           VARCHAR(100) NOT NULL,
    email               CITEXT NOT NULL UNIQUE,
    telefono            VARCHAR(20),
    password_hash       VARCHAR(255) NOT NULL,
    tipo_documento      VARCHAR(20),
    numero_documento    VARCHAR(20),
    foto_url            VARCHAR(500),
    estado              VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE_VERIFICACION',
    email_verificado    BOOLEAN NOT NULL DEFAULT FALSE,
    telefono_verificado BOOLEAN NOT NULL DEFAULT FALSE,
    ultimo_acceso       TIMESTAMPTZ,
    intentos_fallidos   INTEGER NOT NULL DEFAULT 0,
    bloqueado_hasta     TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at          TIMESTAMPTZ,

    CONSTRAINT ck_usuario_estado CHECK (
        estado IN ('PENDIENTE_VERIFICACION', 'ACTIVO', 'BLOQUEADO',
                   'SUSPENDIDO', 'ELIMINADO')
    ),
    CONSTRAINT ck_usuario_tipo_documento CHECK (
        tipo_documento IS NULL OR
        tipo_documento IN ('DNI', 'CE', 'PASAPORTE', 'RUC', 'OTRO')
    ),
    CONSTRAINT ck_usuario_intentos CHECK (intentos_fallidos >= 0)
);

CREATE UNIQUE INDEX uq_usuarios_documento_activo
    ON usuarios (tipo_documento, numero_documento)
    WHERE numero_documento IS NOT NULL
      AND deleted_at IS NULL;

CREATE TABLE usuario_roles (
    usuario_id          UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    rol_id              UUID NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
    asignado_at         TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    asignado_por        UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    PRIMARY KEY (usuario_id, rol_id)
);

CREATE TABLE refresh_tokens (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id          UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    token_hash          VARCHAR(255) NOT NULL UNIQUE,
    expira_at           TIMESTAMPTZ NOT NULL,
    revocado            BOOLEAN NOT NULL DEFAULT FALSE,
    revocado_at         TIMESTAMPTZ,
    ip_creacion         VARCHAR(50),
    user_agent          VARCHAR(500),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_refresh_token_fechas CHECK (
        revocado_at IS NULL OR revocado_at >= created_at
    )
);

CREATE TABLE tokens_seguridad (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id          UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tipo                VARCHAR(30) NOT NULL,
    token_hash          VARCHAR(255) NOT NULL UNIQUE,
    expira_at           TIMESTAMPTZ NOT NULL,
    usado               BOOLEAN NOT NULL DEFAULT FALSE,
    usado_at            TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_token_seguridad_tipo CHECK (
        tipo IN ('VERIFICACION_EMAIL', 'RECUPERACION_PASSWORD')
    )
);

-- ============================================================================
-- 4. ORGANIZACIONES Y DIRECCIONES
-- ============================================================================

CREATE TABLE tipos_organizacion (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo              VARCHAR(40) NOT NULL UNIQUE,
    nombre              VARCHAR(100) NOT NULL,
    tipo_actor          VARCHAR(20) NOT NULL,
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_tipo_organizacion_actor CHECK (
        tipo_actor IN ('DONANTE', 'RECEPTOR', 'AMBOS')
    )
);

CREATE TABLE organizaciones (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_organizacion     VARCHAR(20) NOT NULL UNIQUE
                            DEFAULT ('ORG-' || LPAD(nextval('seq_codigo_organizacion')::TEXT, 8, '0')),
    tipo_organizacion_id    UUID NOT NULL REFERENCES tipos_organizacion(id) ON DELETE RESTRICT,
    razon_social            VARCHAR(200) NOT NULL,
    nombre_comercial        VARCHAR(200),
    ruc                     VARCHAR(11),
    descripcion             TEXT,
    telefono                VARCHAR(20),
    email                   CITEXT,
    sitio_web               VARCHAR(250),
    logo_url                VARCHAR(500),
    estado_validacion       VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
    fecha_validacion        TIMESTAMPTZ,
    validado_por            UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    observacion_validacion  VARCHAR(500),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at              TIMESTAMPTZ,

    CONSTRAINT ck_organizacion_estado CHECK (
        estado_validacion IN ('PENDIENTE', 'EN_REVISION', 'APROBADA',
                              'OBSERVADA', 'RECHAZADA', 'SUSPENDIDA')
    ),
    CONSTRAINT ck_organizacion_ruc CHECK (
        ruc IS NULL OR ruc ~ '^[0-9]{11}$'
    )
);

CREATE UNIQUE INDEX uq_organizaciones_ruc_activo
    ON organizaciones (ruc)
    WHERE ruc IS NOT NULL
      AND deleted_at IS NULL;

CREATE TABLE organizacion_usuarios (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organizacion_id     UUID NOT NULL REFERENCES organizaciones(id) ON DELETE CASCADE,
    usuario_id          UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    cargo               VARCHAR(100),
    es_responsable      BOOLEAN NOT NULL DEFAULT FALSE,
    estado              VARCHAR(20) NOT NULL DEFAULT 'ACTIVO',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_organizacion_usuario UNIQUE (organizacion_id, usuario_id),
    CONSTRAINT ck_organizacion_usuario_estado CHECK (
        estado IN ('ACTIVO', 'INACTIVO', 'PENDIENTE')
    )
);

CREATE TABLE direcciones (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id          UUID REFERENCES usuarios(id) ON DELETE CASCADE,
    organizacion_id     UUID REFERENCES organizaciones(id) ON DELETE CASCADE,
    tipo                VARCHAR(30) NOT NULL DEFAULT 'PRINCIPAL',
    departamento        VARCHAR(100),
    provincia           VARCHAR(100),
    distrito            VARCHAR(100) NOT NULL,
    ubigeo              VARCHAR(6),
    direccion           VARCHAR(250) NOT NULL,
    referencia          VARCHAR(250),
    latitude            NUMERIC(10,8),
    longitude           NUMERIC(11,8),
    ubicacion           GEOGRAPHY(POINT, 4326),
    principal           BOOLEAN NOT NULL DEFAULT FALSE,
    activa              BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_direccion_propietario CHECK (
        num_nonnulls(usuario_id, organizacion_id) = 1
    ),
    CONSTRAINT ck_direccion_coordenadas CHECK (
        (latitude IS NULL AND longitude IS NULL)
        OR
        (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180)
    )
);

CREATE UNIQUE INDEX uq_direccion_principal_usuario
    ON direcciones(usuario_id)
    WHERE usuario_id IS NOT NULL
      AND principal = TRUE
      AND activa = TRUE;

CREATE UNIQUE INDEX uq_direccion_principal_organizacion
    ON direcciones(organizacion_id)
    WHERE organizacion_id IS NOT NULL
      AND principal = TRUE
      AND activa = TRUE;

CREATE TABLE documentos_organizacion (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organizacion_id     UUID NOT NULL REFERENCES organizaciones(id) ON DELETE CASCADE,
    tipo_documento      VARCHAR(40) NOT NULL,
    numero_documento    VARCHAR(50),
    archivo_url         VARCHAR(500) NOT NULL,
    archivo_public_id   VARCHAR(250),
    estado_validacion   VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
    observacion         VARCHAR(500),
    validado_por        UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    fecha_validacion    TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_documento_org_estado CHECK (
        estado_validacion IN ('PENDIENTE', 'APROBADO', 'OBSERVADO', 'RECHAZADO')
    )
);

-- ============================================================================
-- 5. CATÁLOGOS
-- ============================================================================

CREATE TABLE categorias_alimento (
    id                          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo                      VARCHAR(40) NOT NULL UNIQUE,
    nombre                      VARCHAR(100) NOT NULL,
    descripcion                 VARCHAR(250),
    requiere_refrigeracion      BOOLEAN NOT NULL DEFAULT FALSE,
    horas_alerta_vencimiento    INTEGER NOT NULL DEFAULT 24,
    activo                      BOOLEAN NOT NULL DEFAULT TRUE,
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_categoria_horas_alerta CHECK (horas_alerta_vencimiento >= 0)
);

CREATE TABLE unidades_medida (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo              VARCHAR(20) NOT NULL UNIQUE,
    nombre              VARCHAR(60) NOT NULL,
    abreviatura         VARCHAR(10) NOT NULL,
    permite_decimales   BOOLEAN NOT NULL DEFAULT TRUE,
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 6. PUBLICACIONES
-- ============================================================================

CREATE TABLE publicaciones (
    id                          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_publicacion          VARCHAR(20) NOT NULL UNIQUE
                                DEFAULT ('PUB-' || LPAD(nextval('seq_codigo_publicacion')::TEXT, 8, '0')),
    donante_id                  UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    organizacion_id             UUID REFERENCES organizaciones(id) ON DELETE RESTRICT,
    categoria_id                UUID NOT NULL REFERENCES categorias_alimento(id) ON DELETE RESTRICT,
    unidad_medida_id            UUID NOT NULL REFERENCES unidades_medida(id) ON DELETE RESTRICT,
    direccion_id                UUID NOT NULL REFERENCES direcciones(id) ON DELETE RESTRICT,
    nombre_alimento             VARCHAR(150) NOT NULL,
    descripcion                 TEXT,
    cantidad_inicial            NUMERIC(12,2) NOT NULL,
    cantidad_disponible         NUMERIC(12,2) NOT NULL DEFAULT 0,
    cantidad_reservada          NUMERIC(12,2) NOT NULL DEFAULT 0,
    cantidad_entregada          NUMERIC(12,2) NOT NULL DEFAULT 0,
    cantidad_descartada         NUMERIC(12,2) NOT NULL DEFAULT 0,
    fecha_elaboracion           TIMESTAMPTZ,
    fecha_vencimiento           TIMESTAMPTZ NOT NULL,
    fecha_limite_recojo         TIMESTAMPTZ NOT NULL,
    requiere_refrigeracion      BOOLEAN NOT NULL DEFAULT FALSE,
    condiciones_conservacion    VARCHAR(500),
    estado                      VARCHAR(30) NOT NULL DEFAULT 'BORRADOR',
    motivo_cancelacion          VARCHAR(500),
    visible_desde               TIMESTAMPTZ,
    publicado_at                TIMESTAMPTZ,
    version                     INTEGER NOT NULL DEFAULT 0,
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    search_vector               TSVECTOR GENERATED ALWAYS AS (
        to_tsvector(
            'spanish',
            COALESCE(nombre_alimento, '') || ' ' || COALESCE(descripcion, '')
        )
    ) STORED,

    CONSTRAINT ck_publicacion_estado CHECK (
        estado IN ('BORRADOR', 'PENDIENTE_REVISION', 'PUBLICADA',
                   'PARCIALMENTE_RESERVADA', 'RESERVADA', 'AGOTADA',
                   'VENCIDA', 'CANCELADA', 'BLOQUEADA', 'ENTREGADA')
    ),
    CONSTRAINT ck_publicacion_cantidades_positivas CHECK (
        cantidad_inicial > 0
        AND cantidad_disponible >= 0
        AND cantidad_reservada >= 0
        AND cantidad_entregada >= 0
        AND cantidad_descartada >= 0
    ),
    CONSTRAINT ck_publicacion_balance_stock CHECK (
        cantidad_inicial =
            cantidad_disponible +
            cantidad_reservada +
            cantidad_entregada +
            cantidad_descartada
    ),
    CONSTRAINT ck_publicacion_fechas CHECK (
        (fecha_elaboracion IS NULL OR fecha_elaboracion <= fecha_vencimiento)
        AND fecha_limite_recojo <= fecha_vencimiento
    )
);

CREATE TABLE publicacion_imagenes (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    publicacion_id      UUID NOT NULL REFERENCES publicaciones(id) ON DELETE CASCADE,
    url                 VARCHAR(500) NOT NULL,
    public_id           VARCHAR(250),
    principal           BOOLEAN NOT NULL DEFAULT FALSE,
    orden               INTEGER NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_imagen_orden CHECK (orden >= 0)
);

CREATE UNIQUE INDEX uq_publicacion_imagen_principal
    ON publicacion_imagenes(publicacion_id)
    WHERE principal = TRUE;

-- ============================================================================
-- 7. SOLICITUDES, RESERVAS Y ENTREGAS
-- ============================================================================

CREATE TABLE solicitudes_donacion (
    id                          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_solicitud            VARCHAR(20) NOT NULL UNIQUE
                                DEFAULT ('SOL-' || LPAD(nextval('seq_codigo_solicitud')::TEXT, 8, '0')),
    publicacion_id              UUID NOT NULL REFERENCES publicaciones(id) ON DELETE RESTRICT,
    receptor_id                 UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    organizacion_receptora_id   UUID REFERENCES organizaciones(id) ON DELETE RESTRICT,
    cantidad_solicitada         NUMERIC(12,2) NOT NULL,
    mensaje                     VARCHAR(500),
    estado                      VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
    motivo_rechazo              VARCHAR(500),
    fecha_solicitud             TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_respuesta             TIMESTAMPTZ,
    respondido_por              UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    expires_at                  TIMESTAMPTZ,
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_solicitud_estado CHECK (
        estado IN ('PENDIENTE', 'APROBADA', 'RECHAZADA',
                   'CANCELADA', 'VENCIDA', 'COMPLETADA')
    ),
    CONSTRAINT ck_solicitud_cantidad CHECK (cantidad_solicitada > 0)
);

CREATE UNIQUE INDEX uq_solicitud_activa_receptor_publicacion
    ON solicitudes_donacion(publicacion_id, receptor_id)
    WHERE estado IN ('PENDIENTE', 'APROBADA');

CREATE TABLE reservas (
    id                          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_reserva              VARCHAR(20) NOT NULL UNIQUE
                                DEFAULT ('RES-' || LPAD(nextval('seq_codigo_reserva')::TEXT, 8, '0')),
    solicitud_id                UUID NOT NULL UNIQUE REFERENCES solicitudes_donacion(id) ON DELETE RESTRICT,
    publicacion_id              UUID NOT NULL REFERENCES publicaciones(id) ON DELETE RESTRICT,
    donante_id                  UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    receptor_id                 UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    cantidad_reservada          NUMERIC(12,2) NOT NULL,
    fecha_reserva               TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_programada_recojo     TIMESTAMPTZ,
    estado                      VARCHAR(30) NOT NULL DEFAULT 'CONFIRMADA',
    codigo_confirmacion         VARCHAR(10),
    qr_token                    VARCHAR(255),
    qr_expires_at               TIMESTAMPTZ,
    fecha_cancelacion           TIMESTAMPTZ,
    motivo_cancelacion          VARCHAR(500),
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_reserva_estado CHECK (
        estado IN ('PENDIENTE_CONFIRMACION', 'CONFIRMADA',
                   'LISTA_PARA_RECOJO', 'EN_PROCESO', 'ENTREGADA',
                   'NO_RECOGIDA', 'CANCELADA', 'VENCIDA')
    ),
    CONSTRAINT ck_reserva_cantidad CHECK (cantidad_reservada > 0)
);

CREATE TABLE entregas (
    id                              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_entrega                  VARCHAR(20) NOT NULL UNIQUE
                                    DEFAULT ('ENT-' || LPAD(nextval('seq_codigo_entrega')::TEXT, 8, '0')),
    reserva_id                      UUID NOT NULL UNIQUE REFERENCES reservas(id) ON DELETE RESTRICT,
    cantidad_entregada              NUMERIC(12,2) NOT NULL,
    numero_beneficiarios            INTEGER,
    fecha_entrega                   TIMESTAMPTZ,
    latitud_entrega                 NUMERIC(10,8),
    longitud_entrega                NUMERIC(11,8),
    confirmada_donante              BOOLEAN NOT NULL DEFAULT FALSE,
    confirmada_receptor             BOOLEAN NOT NULL DEFAULT FALSE,
    fecha_confirmacion_donante      TIMESTAMPTZ,
    fecha_confirmacion_receptor     TIMESTAMPTZ,
    evidencia_url                   VARCHAR(500),
    observacion                     VARCHAR(500),
    estado                          VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
    created_at                      TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                      TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_entrega_estado CHECK (
        estado IN ('PENDIENTE', 'PARCIALMENTE_CONFIRMADA',
                   'ENTREGADA', 'OBSERVADA', 'CANCELADA')
    ),
    CONSTRAINT ck_entrega_cantidad CHECK (cantidad_entregada > 0),
    CONSTRAINT ck_entrega_beneficiarios CHECK (
        numero_beneficiarios IS NULL OR numero_beneficiarios >= 0
    ),
    CONSTRAINT ck_entrega_coordenadas CHECK (
        (latitud_entrega IS NULL AND longitud_entrega IS NULL)
        OR
        (latitud_entrega BETWEEN -90 AND 90
         AND longitud_entrega BETWEEN -180 AND 180)
    )
);

-- ============================================================================
-- 8. NOTIFICACIONES, DISPOSITIVOS, VALORACIONES E INCIDENCIAS
-- ============================================================================

CREATE TABLE notificaciones (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id          UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tipo                VARCHAR(40) NOT NULL,
    titulo              VARCHAR(150) NOT NULL,
    mensaje             VARCHAR(500) NOT NULL,
    referencia_tipo     VARCHAR(40),
    referencia_id       UUID,
    canal               VARCHAR(20) NOT NULL DEFAULT 'IN_APP',
    leida               BOOLEAN NOT NULL DEFAULT FALSE,
    enviada             BOOLEAN NOT NULL DEFAULT FALSE,
    fecha_envio         TIMESTAMPTZ,
    fecha_lectura       TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_notificacion_canal CHECK (
        canal IN ('IN_APP', 'PUSH', 'EMAIL', 'WHATSAPP')
    )
);

CREATE TABLE dispositivos_usuario (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id          UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    plataforma          VARCHAR(20) NOT NULL,
    device_token        VARCHAR(500) NOT NULL UNIQUE,
    device_id           VARCHAR(200),
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    ultimo_acceso       TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_dispositivo_plataforma CHECK (
        plataforma IN ('IOS', 'ANDROID', 'WEB')
    )
);

CREATE TABLE valoraciones (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reserva_id          UUID NOT NULL REFERENCES reservas(id) ON DELETE CASCADE,
    evaluador_id        UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    evaluado_id         UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    puntuacion          SMALLINT NOT NULL,
    comentario          VARCHAR(500),
    tipo_evaluacion     VARCHAR(20) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_valoracion_reserva_evaluador UNIQUE (reserva_id, evaluador_id),
    CONSTRAINT ck_valoracion_puntuacion CHECK (puntuacion BETWEEN 1 AND 5),
    CONSTRAINT ck_valoracion_tipo CHECK (
        tipo_evaluacion IN ('DONANTE_A_RECEPTOR', 'RECEPTOR_A_DONANTE')
    ),
    CONSTRAINT ck_valoracion_personas CHECK (evaluador_id <> evaluado_id)
);

CREATE TABLE incidencias (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_incidencia       VARCHAR(20) NOT NULL UNIQUE
                            DEFAULT ('INC-' || LPAD(nextval('seq_codigo_incidencia')::TEXT, 8, '0')),
    reportado_por           UUID NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    usuario_reportado_id    UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    publicacion_id          UUID REFERENCES publicaciones(id) ON DELETE SET NULL,
    reserva_id              UUID REFERENCES reservas(id) ON DELETE SET NULL,
    tipo                    VARCHAR(40) NOT NULL,
    asunto                  VARCHAR(150) NOT NULL,
    descripcion             TEXT NOT NULL,
    prioridad               VARCHAR(20) NOT NULL DEFAULT 'MEDIA',
    estado                  VARCHAR(30) NOT NULL DEFAULT 'ABIERTA',
    atendido_por            UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    respuesta               TEXT,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at             TIMESTAMPTZ,

    CONSTRAINT ck_incidencia_prioridad CHECK (
        prioridad IN ('BAJA', 'MEDIA', 'ALTA', 'CRITICA')
    ),
    CONSTRAINT ck_incidencia_estado CHECK (
        estado IN ('ABIERTA', 'EN_REVISION', 'RESUELTA', 'CERRADA', 'DESCARTADA')
    )
);

-- ============================================================================
-- 9. AUDITORÍA
-- ============================================================================

CREATE TABLE auditoria (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id          UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    username            VARCHAR(150),
    modulo              VARCHAR(80) NOT NULL,
    entidad             VARCHAR(100) NOT NULL,
    entidad_id          UUID,
    accion              VARCHAR(40) NOT NULL,
    valor_anterior      JSONB,
    valor_nuevo         JSONB,
    ip_address          VARCHAR(50),
    user_agent          VARCHAR(500),
    endpoint            VARCHAR(250),
    metodo_http         VARCHAR(10),
    correlation_id      UUID,
    resultado           VARCHAR(30) NOT NULL DEFAULT 'EXITOSO',
    detalle_error       TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_auditoria_accion CHECK (
        accion IN ('INSERT', 'UPDATE', 'DELETE', 'LOGIN',
                   'LOGOUT', 'ERROR', 'BUSINESS_ACTION')
    ),
    CONSTRAINT ck_auditoria_resultado CHECK (
        resultado IN ('EXITOSO', 'FALLIDO')
    )
);

-- ============================================================================
-- 10. CONFIGURACIÓN DEL SISTEMA
-- ============================================================================

CREATE TABLE configuracion_sistema (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    clave               VARCHAR(100) NOT NULL UNIQUE,
    valor               TEXT NOT NULL,
    descripcion         VARCHAR(250),
    tipo_dato           VARCHAR(20) NOT NULL DEFAULT 'STRING',
    editable            BOOLEAN NOT NULL DEFAULT TRUE,
    updated_by          UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_config_tipo CHECK (
        tipo_dato IN ('STRING', 'INTEGER', 'DECIMAL', 'BOOLEAN', 'JSON')
    )
);

-- ============================================================================
-- 11. FUNCIONES GENERALES Y TRIGGERS
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION fn_sincronizar_ubicacion()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.latitude IS NULL OR NEW.longitude IS NULL THEN
        NEW.ubicacion := NULL;
    ELSE
        IF NEW.latitude NOT BETWEEN -90 AND 90
           OR NEW.longitude NOT BETWEEN -180 AND 180 THEN
            RAISE EXCEPTION 'Coordenadas geográficas fuera del rango permitido';
        END IF;

        NEW.ubicacion := ST_SetSRID(
            ST_MakePoint(NEW.longitude, NEW.latitude),
            4326
        )::GEOGRAPHY;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_direcciones_ubicacion
BEFORE INSERT OR UPDATE OF latitude, longitude
ON direcciones
FOR EACH ROW
EXECUTE FUNCTION fn_sincronizar_ubicacion();

CREATE OR REPLACE FUNCTION fn_inicializar_publicacion()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.cantidad_disponible = 0
           AND NEW.cantidad_reservada = 0
           AND NEW.cantidad_entregada = 0
           AND NEW.cantidad_descartada = 0 THEN
            NEW.cantidad_disponible := NEW.cantidad_inicial;
        END IF;
    END IF;

    IF NEW.estado IN ('PENDIENTE_REVISION', 'PUBLICADA')
       AND NEW.fecha_vencimiento <= CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'No se puede publicar un alimento vencido';
    END IF;

    IF NEW.estado = 'PUBLICADA' AND NEW.publicado_at IS NULL THEN
        NEW.publicado_at := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_publicaciones_inicializar
BEFORE INSERT OR UPDATE
ON publicaciones
FOR EACH ROW
EXECUTE FUNCTION fn_inicializar_publicacion();

CREATE OR REPLACE FUNCTION fn_usuario_tiene_rol(
    p_usuario_id UUID,
    p_codigo_rol VARCHAR
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM usuario_roles ur
        JOIN roles r ON r.id = ur.rol_id
        WHERE ur.usuario_id = p_usuario_id
          AND r.codigo = p_codigo_rol
          AND r.activo = TRUE
    );
$$;

-- El backend puede establecer contexto por transacción:
-- SELECT set_config('app.usuario_id', 'uuid-del-usuario', true);
-- SELECT set_config('app.username', 'correo@dominio.com', true);
-- SELECT set_config('app.ip_address', '127.0.0.1', true);
-- SELECT set_config('app.user_agent', 'FoodLink iOS', true);
-- SELECT set_config('app.endpoint', '/api/...', true);
-- SELECT set_config('app.metodo_http', 'POST', true);
-- SELECT set_config('app.correlation_id', 'uuid-correlacion', true);

CREATE OR REPLACE FUNCTION fn_auditar_cambio()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_anterior       JSONB;
    v_nuevo          JSONB;
    v_entidad_id     UUID;
    v_usuario_id     UUID;
    v_correlation_id UUID;
    v_id_texto       TEXT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_nuevo := to_jsonb(NEW);
    ELSIF TG_OP = 'UPDATE' THEN
        v_anterior := to_jsonb(OLD);
        v_nuevo := to_jsonb(NEW);
    ELSIF TG_OP = 'DELETE' THEN
        v_anterior := to_jsonb(OLD);
    END IF;

    -- No se almacenan secretos ni credenciales en la auditoría.
    IF v_anterior IS NOT NULL THEN
        v_anterior := v_anterior - ARRAY[
            'password_hash',
            'qr_token',
            'codigo_confirmacion',
            'device_token',
            'token_hash'
        ];
    END IF;

    IF v_nuevo IS NOT NULL THEN
        v_nuevo := v_nuevo - ARRAY[
            'password_hash',
            'qr_token',
            'codigo_confirmacion',
            'device_token',
            'token_hash'
        ];
    END IF;

    -- Algunas tablas poseen PK compuesta, por eso se obtiene el identificador
    -- desde el JSON en lugar de asumir que siempre existe una columna "id".
    v_id_texto := COALESCE(
        v_nuevo ->> 'id',
        v_anterior ->> 'id',
        v_nuevo ->> 'usuario_id',
        v_anterior ->> 'usuario_id'
    );

    BEGIN
        v_entidad_id := NULLIF(v_id_texto, '')::UUID;
    EXCEPTION WHEN OTHERS THEN
        v_entidad_id := NULL;
    END;

    BEGIN
        v_usuario_id :=
            NULLIF(current_setting('app.usuario_id', TRUE), '')::UUID;
    EXCEPTION WHEN OTHERS THEN
        v_usuario_id := NULL;
    END;

    BEGIN
        v_correlation_id :=
            NULLIF(current_setting('app.correlation_id', TRUE), '')::UUID;
    EXCEPTION WHEN OTHERS THEN
        v_correlation_id := NULL;
    END;

    INSERT INTO auditoria (
        usuario_id,
        username,
        modulo,
        entidad,
        entidad_id,
        accion,
        valor_anterior,
        valor_nuevo,
        ip_address,
        user_agent,
        endpoint,
        metodo_http,
        correlation_id,
        resultado
    )
    VALUES (
        v_usuario_id,
        NULLIF(current_setting('app.username', TRUE), ''),
        UPPER(TG_TABLE_NAME),
        TG_TABLE_NAME,
        v_entidad_id,
        TG_OP,
        v_anterior,
        v_nuevo,
        NULLIF(current_setting('app.ip_address', TRUE), ''),
        NULLIF(current_setting('app.user_agent', TRUE), ''),
        NULLIF(current_setting('app.endpoint', TRUE), ''),
        NULLIF(current_setting('app.metodo_http', TRUE), ''),
        v_correlation_id,
        'EXITOSO'
    );

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;

-- Triggers updated_at
DO $$
DECLARE
    v_tabla TEXT;
BEGIN
    FOREACH v_tabla IN ARRAY ARRAY[
        'roles',
        'usuarios',
        'tipos_organizacion',
        'organizaciones',
        'organizacion_usuarios',
        'direcciones',
        'documentos_organizacion',
        'categorias_alimento',
        'unidades_medida',
        'publicaciones',
        'solicitudes_donacion',
        'reservas',
        'entregas',
        'dispositivos_usuario',
        'incidencias',
        'configuracion_sistema'
    ]
    LOOP
        EXECUTE format(
            'CREATE TRIGGER trg_%I_updated_at
             BEFORE UPDATE ON %I
             FOR EACH ROW
             EXECUTE FUNCTION fn_set_updated_at()',
            v_tabla,
            v_tabla
        );
    END LOOP;
END;
$$;

-- Triggers de auditoría
DO $$
DECLARE
    v_tabla TEXT;
BEGIN
    FOREACH v_tabla IN ARRAY ARRAY[
        'usuarios',
        'usuario_roles',
        'organizaciones',
        'organizacion_usuarios',
        'direcciones',
        'documentos_organizacion',
        'categorias_alimento',
        'unidades_medida',
        'publicaciones',
        'publicacion_imagenes',
        'solicitudes_donacion',
        'reservas',
        'entregas',
        'valoraciones',
        'incidencias',
        'configuracion_sistema'
    ]
    LOOP
        EXECUTE format(
            'CREATE TRIGGER trg_%I_auditoria
             AFTER INSERT OR UPDATE OR DELETE ON %I
             FOR EACH ROW
             EXECUTE FUNCTION fn_auditar_cambio()',
            v_tabla,
            v_tabla
        );
    END LOOP;
END;
$$;

-- ============================================================================
-- 12. FUNCIONES DE NEGOCIO
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_crear_solicitud(
    p_publicacion_id UUID,
    p_receptor_id UUID,
    p_organizacion_receptora_id UUID DEFAULT NULL,
    p_cantidad NUMERIC DEFAULT 1,
    p_mensaje VARCHAR DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
    v_publicacion        publicaciones%ROWTYPE;
    v_solicitud_id       UUID;
    v_expiracion_minutos INTEGER := 30;
BEGIN
    SELECT *
    INTO v_publicacion
    FROM publicaciones
    WHERE id = p_publicacion_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Publicación no encontrada: %', p_publicacion_id;
    END IF;

    IF p_receptor_id = v_publicacion.donante_id THEN
        RAISE EXCEPTION 'El donante no puede solicitar su propia publicación';
    END IF;

    IF v_publicacion.estado NOT IN (
        'PUBLICADA', 'PARCIALMENTE_RESERVADA'
    ) THEN
        RAISE EXCEPTION 'La publicación no se encuentra disponible';
    END IF;

    IF v_publicacion.fecha_vencimiento <= CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'La publicación ya venció';
    END IF;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad solicitada debe ser mayor que cero';
    END IF;

    IF p_cantidad > v_publicacion.cantidad_disponible THEN
        RAISE EXCEPTION
            'Stock insuficiente. Disponible: %, solicitado: %',
            v_publicacion.cantidad_disponible,
            p_cantidad;
    END IF;

    IF NOT fn_usuario_tiene_rol(p_receptor_id, 'RECEPTOR')
       AND NOT fn_usuario_tiene_rol(p_receptor_id, 'ADMIN') THEN
        RAISE EXCEPTION 'El usuario no posee el rol RECEPTOR';
    END IF;

    IF p_organizacion_receptora_id IS NOT NULL
       AND NOT EXISTS (
            SELECT 1
            FROM organizacion_usuarios ou
            WHERE ou.organizacion_id = p_organizacion_receptora_id
              AND ou.usuario_id = p_receptor_id
              AND ou.estado = 'ACTIVO'
       ) THEN
        RAISE EXCEPTION
            'El receptor no pertenece a la organización seleccionada';
    END IF;

    BEGIN
        SELECT valor::INTEGER
        INTO v_expiracion_minutos
        FROM configuracion_sistema
        WHERE clave = 'SOLICITUD_EXPIRACION_MINUTOS';
    EXCEPTION WHEN OTHERS THEN
        v_expiracion_minutos := 30;
    END;

    INSERT INTO solicitudes_donacion (
        publicacion_id,
        receptor_id,
        organizacion_receptora_id,
        cantidad_solicitada,
        mensaje,
        estado,
        expires_at
    )
    VALUES (
        p_publicacion_id,
        p_receptor_id,
        p_organizacion_receptora_id,
        p_cantidad,
        LEFT(p_mensaje, 500),
        'PENDIENTE',
        CURRENT_TIMESTAMP +
            make_interval(mins => GREATEST(v_expiracion_minutos, 1))
    )
    RETURNING id INTO v_solicitud_id;

    INSERT INTO notificaciones (
        usuario_id,
        tipo,
        titulo,
        mensaje,
        referencia_tipo,
        referencia_id,
        canal
    )
    VALUES (
        v_publicacion.donante_id,
        'NUEVA_SOLICITUD',
        'Nueva solicitud de donación',
        'Se recibió una solicitud para tu publicación.',
        'SOLICITUD',
        v_solicitud_id,
        'IN_APP'
    );

    RETURN v_solicitud_id;
END;
$$;

CREATE OR REPLACE FUNCTION fn_aprobar_solicitud(
    p_solicitud_id UUID,
    p_usuario_respuesta UUID,
    p_fecha_programada_recojo TIMESTAMPTZ DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
    v_solicitud    solicitudes_donacion%ROWTYPE;
    v_publicacion  publicaciones%ROWTYPE;
    v_reserva_id   UUID;
    v_es_admin     BOOLEAN;
    v_nuevo_estado VARCHAR(30);
BEGIN
    SELECT *
    INTO v_solicitud
    FROM solicitudes_donacion
    WHERE id = p_solicitud_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Solicitud no encontrada: %', p_solicitud_id;
    END IF;

    IF v_solicitud.estado <> 'PENDIENTE' THEN
        RAISE EXCEPTION 'La solicitud no se encuentra pendiente';
    END IF;

    IF v_solicitud.expires_at IS NOT NULL
       AND v_solicitud.expires_at <= CURRENT_TIMESTAMP THEN
        UPDATE solicitudes_donacion
        SET estado = 'VENCIDA'
        WHERE id = p_solicitud_id;

        RAISE EXCEPTION 'La solicitud ha vencido';
    END IF;

    SELECT *
    INTO v_publicacion
    FROM publicaciones
    WHERE id = v_solicitud.publicacion_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Publicación no encontrada';
    END IF;

    v_es_admin := fn_usuario_tiene_rol(p_usuario_respuesta, 'ADMIN');

    IF p_usuario_respuesta <> v_publicacion.donante_id
       AND NOT v_es_admin THEN
        RAISE EXCEPTION 'El usuario no está autorizado para aprobar esta solicitud';
    END IF;

    IF v_publicacion.estado NOT IN (
        'PUBLICADA', 'PARCIALMENTE_RESERVADA'
    ) THEN
        RAISE EXCEPTION 'La publicación no está disponible para reservas';
    END IF;

    IF v_publicacion.fecha_vencimiento <= CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'La publicación ya venció';
    END IF;

    IF v_solicitud.cantidad_solicitada >
       v_publicacion.cantidad_disponible THEN
        RAISE EXCEPTION
            'Stock insuficiente. Disponible: %, solicitado: %',
            v_publicacion.cantidad_disponible,
            v_solicitud.cantidad_solicitada;
    END IF;

    IF v_publicacion.cantidad_disponible -
       v_solicitud.cantidad_solicitada = 0 THEN
        v_nuevo_estado := 'RESERVADA';
    ELSE
        v_nuevo_estado := 'PARCIALMENTE_RESERVADA';
    END IF;

    UPDATE publicaciones
    SET cantidad_disponible =
            cantidad_disponible - v_solicitud.cantidad_solicitada,
        cantidad_reservada =
            cantidad_reservada + v_solicitud.cantidad_solicitada,
        estado = v_nuevo_estado,
        version = version + 1
    WHERE id = v_publicacion.id;

    UPDATE solicitudes_donacion
    SET estado = 'APROBADA',
        fecha_respuesta = CURRENT_TIMESTAMP,
        respondido_por = p_usuario_respuesta
    WHERE id = v_solicitud.id;

    INSERT INTO reservas (
        solicitud_id,
        publicacion_id,
        donante_id,
        receptor_id,
        cantidad_reservada,
        fecha_programada_recojo,
        estado,
        codigo_confirmacion,
        qr_token,
        qr_expires_at
    )
    VALUES (
        v_solicitud.id,
        v_publicacion.id,
        v_publicacion.donante_id,
        v_solicitud.receptor_id,
        v_solicitud.cantidad_solicitada,
        p_fecha_programada_recojo,
        'CONFIRMADA',
        UPPER(SUBSTRING(ENCODE(gen_random_bytes(6), 'hex') FROM 1 FOR 8)),
        ENCODE(gen_random_bytes(32), 'hex'),
        LEAST(
            v_publicacion.fecha_limite_recojo,
            CURRENT_TIMESTAMP + INTERVAL '24 hours'
        )
    )
    RETURNING id INTO v_reserva_id;

    INSERT INTO notificaciones (
        usuario_id,
        tipo,
        titulo,
        mensaje,
        referencia_tipo,
        referencia_id,
        canal
    )
    VALUES (
        v_solicitud.receptor_id,
        'SOLICITUD_APROBADA',
        'Solicitud aprobada',
        'Tu solicitud de donación fue aprobada.',
        'RESERVA',
        v_reserva_id,
        'IN_APP'
    );

    RETURN v_reserva_id;
END;
$$;

CREATE OR REPLACE FUNCTION fn_rechazar_solicitud(
    p_solicitud_id UUID,
    p_usuario_respuesta UUID,
    p_motivo VARCHAR
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_solicitud   solicitudes_donacion%ROWTYPE;
    v_publicacion publicaciones%ROWTYPE;
    v_es_admin    BOOLEAN;
BEGIN
    SELECT *
    INTO v_solicitud
    FROM solicitudes_donacion
    WHERE id = p_solicitud_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Solicitud no encontrada';
    END IF;

    IF v_solicitud.estado <> 'PENDIENTE' THEN
        RAISE EXCEPTION 'Solo se pueden rechazar solicitudes pendientes';
    END IF;

    SELECT *
    INTO v_publicacion
    FROM publicaciones
    WHERE id = v_solicitud.publicacion_id;

    v_es_admin := fn_usuario_tiene_rol(p_usuario_respuesta, 'ADMIN');

    IF p_usuario_respuesta <> v_publicacion.donante_id
       AND NOT v_es_admin THEN
        RAISE EXCEPTION 'El usuario no está autorizado para rechazar esta solicitud';
    END IF;

    UPDATE solicitudes_donacion
    SET estado = 'RECHAZADA',
        motivo_rechazo = LEFT(COALESCE(p_motivo, 'Sin motivo indicado'), 500),
        fecha_respuesta = CURRENT_TIMESTAMP,
        respondido_por = p_usuario_respuesta
    WHERE id = p_solicitud_id;

    INSERT INTO notificaciones (
        usuario_id,
        tipo,
        titulo,
        mensaje,
        referencia_tipo,
        referencia_id,
        canal
    )
    VALUES (
        v_solicitud.receptor_id,
        'SOLICITUD_RECHAZADA',
        'Solicitud rechazada',
        'Tu solicitud no pudo ser aprobada.',
        'SOLICITUD',
        p_solicitud_id,
        'IN_APP'
    );
END;
$$;

CREATE OR REPLACE FUNCTION fn_cancelar_reserva(
    p_reserva_id UUID,
    p_usuario_id UUID,
    p_motivo VARCHAR
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_reserva             reservas%ROWTYPE;
    v_publicacion         publicaciones%ROWTYPE;
    v_es_admin            BOOLEAN;
    v_reservada_restante  NUMERIC(12,2);
    v_disponible_nueva    NUMERIC(12,2);
    v_nuevo_estado        VARCHAR(30);
BEGIN
    SELECT *
    INTO v_reserva
    FROM reservas
    WHERE id = p_reserva_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reserva no encontrada';
    END IF;

    IF v_reserva.estado IN (
        'ENTREGADA', 'CANCELADA', 'VENCIDA', 'NO_RECOGIDA'
    ) THEN
        RAISE EXCEPTION 'La reserva ya se encuentra en un estado final';
    END IF;

    v_es_admin := fn_usuario_tiene_rol(p_usuario_id, 'ADMIN');

    IF p_usuario_id NOT IN (v_reserva.donante_id, v_reserva.receptor_id)
       AND NOT v_es_admin THEN
        RAISE EXCEPTION 'El usuario no está autorizado para cancelar esta reserva';
    END IF;

    SELECT *
    INTO v_publicacion
    FROM publicaciones
    WHERE id = v_reserva.publicacion_id
    FOR UPDATE;

    IF v_publicacion.fecha_vencimiento <= CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION
            'La publicación ya venció. Ejecute fn_marcar_publicaciones_vencidas()';
    END IF;

    v_reservada_restante :=
        v_publicacion.cantidad_reservada - v_reserva.cantidad_reservada;

    v_disponible_nueva :=
        v_publicacion.cantidad_disponible + v_reserva.cantidad_reservada;

    IF v_reservada_restante > 0 THEN
        v_nuevo_estado := 'PARCIALMENTE_RESERVADA';
    ELSE
        v_nuevo_estado := 'PUBLICADA';
    END IF;

    UPDATE reservas
    SET estado = 'CANCELADA',
        fecha_cancelacion = CURRENT_TIMESTAMP,
        motivo_cancelacion = LEFT(COALESCE(p_motivo, 'Sin motivo indicado'), 500)
    WHERE id = p_reserva_id;

    UPDATE solicitudes_donacion
    SET estado = 'CANCELADA'
    WHERE id = v_reserva.solicitud_id;

    UPDATE publicaciones
    SET cantidad_reservada = v_reservada_restante,
        cantidad_disponible = v_disponible_nueva,
        estado = v_nuevo_estado,
        version = version + 1
    WHERE id = v_publicacion.id;

    INSERT INTO notificaciones (
        usuario_id,
        tipo,
        titulo,
        mensaje,
        referencia_tipo,
        referencia_id,
        canal
    )
    VALUES
    (
        v_reserva.donante_id,
        'RESERVA_CANCELADA',
        'Reserva cancelada',
        'La reserva fue cancelada.',
        'RESERVA',
        p_reserva_id,
        'IN_APP'
    ),
    (
        v_reserva.receptor_id,
        'RESERVA_CANCELADA',
        'Reserva cancelada',
        'La reserva fue cancelada.',
        'RESERVA',
        p_reserva_id,
        'IN_APP'
    );
END;
$$;

CREATE OR REPLACE FUNCTION fn_confirmar_entrega(
    p_reserva_id UUID,
    p_usuario_id UUID,
    p_cantidad_entregada NUMERIC DEFAULT NULL,
    p_numero_beneficiarios INTEGER DEFAULT NULL,
    p_observacion VARCHAR DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
    v_reserva               reservas%ROWTYPE;
    v_publicacion           publicaciones%ROWTYPE;
    v_entrega               entregas%ROWTYPE;
    v_entrega_id            UUID;
    v_cantidad              NUMERIC(12,2);
    v_es_admin              BOOLEAN;
    v_confirma_donante      BOOLEAN;
    v_confirma_receptor     BOOLEAN;
    v_sobrante              NUMERIC(12,2);
    v_disponible_final      NUMERIC(12,2);
    v_reservada_final       NUMERIC(12,2);
    v_nuevo_estado_pub      VARCHAR(30);
BEGIN
    SELECT *
    INTO v_reserva
    FROM reservas
    WHERE id = p_reserva_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reserva no encontrada';
    END IF;

    IF v_reserva.estado IN ('CANCELADA', 'VENCIDA', 'NO_RECOGIDA') THEN
        RAISE EXCEPTION 'La reserva no puede ser entregada en su estado actual';
    END IF;

    v_es_admin := fn_usuario_tiene_rol(p_usuario_id, 'ADMIN');

    IF p_usuario_id NOT IN (v_reserva.donante_id, v_reserva.receptor_id)
       AND NOT v_es_admin THEN
        RAISE EXCEPTION 'El usuario no participa en la reserva';
    END IF;

    SELECT *
    INTO v_publicacion
    FROM publicaciones
    WHERE id = v_reserva.publicacion_id
    FOR UPDATE;

    SELECT *
    INTO v_entrega
    FROM entregas
    WHERE reserva_id = p_reserva_id
    FOR UPDATE;

    IF NOT FOUND THEN
        v_cantidad := COALESCE(
            p_cantidad_entregada,
            v_reserva.cantidad_reservada
        );

        IF v_cantidad <= 0
           OR v_cantidad > v_reserva.cantidad_reservada THEN
            RAISE EXCEPTION
                'Cantidad entregada inválida. Máximo permitido: %',
                v_reserva.cantidad_reservada;
        END IF;

        INSERT INTO entregas (
            reserva_id,
            cantidad_entregada,
            numero_beneficiarios,
            observacion,
            estado
        )
        VALUES (
            p_reserva_id,
            v_cantidad,
            p_numero_beneficiarios,
            LEFT(p_observacion, 500),
            'PENDIENTE'
        )
        RETURNING * INTO v_entrega;
    ELSE
        IF p_cantidad_entregada IS NOT NULL
           AND p_cantidad_entregada <> v_entrega.cantidad_entregada THEN
            RAISE EXCEPTION
                'La cantidad entregada ya fue registrada y no puede modificarse';
        END IF;

        UPDATE entregas
        SET numero_beneficiarios =
                COALESCE(numero_beneficiarios, p_numero_beneficiarios),
            observacion =
                COALESCE(observacion, LEFT(p_observacion, 500))
        WHERE id = v_entrega.id
        RETURNING * INTO v_entrega;
    END IF;

    IF p_usuario_id = v_reserva.donante_id OR v_es_admin THEN
        UPDATE entregas
        SET confirmada_donante = TRUE,
            fecha_confirmacion_donante =
                COALESCE(fecha_confirmacion_donante, CURRENT_TIMESTAMP)
        WHERE id = v_entrega.id;
    END IF;

    IF p_usuario_id = v_reserva.receptor_id OR v_es_admin THEN
        UPDATE entregas
        SET confirmada_receptor = TRUE,
            fecha_confirmacion_receptor =
                COALESCE(fecha_confirmacion_receptor, CURRENT_TIMESTAMP)
        WHERE id = v_entrega.id;
    END IF;

    SELECT *
    INTO v_entrega
    FROM entregas
    WHERE id = v_entrega.id
    FOR UPDATE;

    v_confirma_donante := v_entrega.confirmada_donante;
    v_confirma_receptor := v_entrega.confirmada_receptor;
    v_entrega_id := v_entrega.id;

    IF v_confirma_donante AND v_confirma_receptor
       AND v_entrega.estado <> 'ENTREGADA' THEN

        v_sobrante :=
            v_reserva.cantidad_reservada - v_entrega.cantidad_entregada;

        v_reservada_final :=
            v_publicacion.cantidad_reservada - v_reserva.cantidad_reservada;

        IF v_publicacion.fecha_vencimiento <= CURRENT_TIMESTAMP THEN
            v_disponible_final := v_publicacion.cantidad_disponible;

            UPDATE publicaciones
            SET cantidad_reservada = v_reservada_final,
                cantidad_entregada =
                    cantidad_entregada + v_entrega.cantidad_entregada,
                cantidad_descartada =
                    cantidad_descartada + v_sobrante,
                estado = CASE
                    WHEN v_reservada_final = 0
                         AND v_disponible_final = 0
                        THEN 'ENTREGADA'
                    ELSE 'VENCIDA'
                END,
                version = version + 1
            WHERE id = v_publicacion.id;
        ELSE
            v_disponible_final :=
                v_publicacion.cantidad_disponible + v_sobrante;

            IF v_reservada_final > 0 THEN
                v_nuevo_estado_pub := 'PARCIALMENTE_RESERVADA';
            ELSIF v_disponible_final > 0 THEN
                v_nuevo_estado_pub := 'PUBLICADA';
            ELSE
                v_nuevo_estado_pub := 'ENTREGADA';
            END IF;

            UPDATE publicaciones
            SET cantidad_reservada = v_reservada_final,
                cantidad_disponible = v_disponible_final,
                cantidad_entregada =
                    cantidad_entregada + v_entrega.cantidad_entregada,
                estado = v_nuevo_estado_pub,
                version = version + 1
            WHERE id = v_publicacion.id;
        END IF;

        UPDATE entregas
        SET estado = 'ENTREGADA',
            fecha_entrega = CURRENT_TIMESTAMP
        WHERE id = v_entrega.id;

        UPDATE reservas
        SET estado = 'ENTREGADA'
        WHERE id = p_reserva_id;

        UPDATE solicitudes_donacion
        SET estado = 'COMPLETADA'
        WHERE id = v_reserva.solicitud_id;

        INSERT INTO notificaciones (
            usuario_id,
            tipo,
            titulo,
            mensaje,
            referencia_tipo,
            referencia_id,
            canal
        )
        VALUES
        (
            v_reserva.donante_id,
            'ENTREGA_CONFIRMADA',
            'Entrega confirmada',
            'La entrega fue confirmada por ambas partes.',
            'ENTREGA',
            v_entrega.id,
            'IN_APP'
        ),
        (
            v_reserva.receptor_id,
            'ENTREGA_CONFIRMADA',
            'Entrega confirmada',
            'La recepción fue confirmada correctamente.',
            'ENTREGA',
            v_entrega.id,
            'IN_APP'
        );
    ELSE
        UPDATE entregas
        SET estado = 'PARCIALMENTE_CONFIRMADA'
        WHERE id = v_entrega.id;
    END IF;

    RETURN v_entrega_id;
END;
$$;

CREATE OR REPLACE FUNCTION fn_marcar_publicaciones_vencidas()
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_total INTEGER := 0;
BEGIN
    -- Vence solicitudes todavía pendientes.
    UPDATE solicitudes_donacion s
    SET estado = 'VENCIDA'
    FROM publicaciones p
    WHERE p.id = s.publicacion_id
      AND s.estado = 'PENDIENTE'
      AND (
          (s.expires_at IS NOT NULL AND s.expires_at <= CURRENT_TIMESTAMP)
          OR p.fecha_vencimiento <= CURRENT_TIMESTAMP
      );

    -- Vence reservas no entregadas.
    UPDATE reservas r
    SET estado = 'VENCIDA'
    FROM publicaciones p
    WHERE p.id = r.publicacion_id
      AND r.estado IN (
          'PENDIENTE_CONFIRMACION',
          'CONFIRMADA',
          'LISTA_PARA_RECOJO',
          'EN_PROCESO'
      )
      AND p.fecha_vencimiento <= CURRENT_TIMESTAMP;

    -- Todo el stock no entregado pasa a descartado.
    UPDATE publicaciones
    SET cantidad_descartada =
            cantidad_descartada +
            cantidad_disponible +
            cantidad_reservada,
        cantidad_disponible = 0,
        cantidad_reservada = 0,
        estado = 'VENCIDA',
        version = version + 1
    WHERE fecha_vencimiento <= CURRENT_TIMESTAMP
      AND estado IN (
          'PUBLICADA',
          'PARCIALMENTE_RESERVADA',
          'RESERVADA'
      );

    GET DIAGNOSTICS v_total = ROW_COUNT;
    RETURN v_total;
END;
$$;

CREATE OR REPLACE FUNCTION fn_buscar_publicaciones_cercanas(
    p_latitude NUMERIC,
    p_longitude NUMERIC,
    p_radio_km NUMERIC DEFAULT 10,
    p_categoria_id UUID DEFAULT NULL,
    p_limite INTEGER DEFAULT 50
)
RETURNS TABLE (
    publicacion_id UUID,
    codigo_publicacion VARCHAR,
    nombre_alimento VARCHAR,
    categoria VARCHAR,
    cantidad_disponible NUMERIC,
    unidad VARCHAR,
    fecha_vencimiento TIMESTAMPTZ,
    distrito VARCHAR,
    distancia_km NUMERIC
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        p.id,
        p.codigo_publicacion,
        p.nombre_alimento,
        ca.nombre,
        p.cantidad_disponible,
        um.abreviatura,
        p.fecha_vencimiento,
        d.distrito,
        ROUND(
            (
                ST_Distance(
                    d.ubicacion,
                    ST_SetSRID(
                        ST_MakePoint(p_longitude, p_latitude),
                        4326
                    )::GEOGRAPHY
                ) / 1000.0
            )::NUMERIC,
            2
        ) AS distancia_km
    FROM publicaciones p
    JOIN direcciones d
      ON d.id = p.direccion_id
    JOIN categorias_alimento ca
      ON ca.id = p.categoria_id
    JOIN unidades_medida um
      ON um.id = p.unidad_medida_id
    WHERE p.estado IN ('PUBLICADA', 'PARCIALMENTE_RESERVADA')
      AND p.cantidad_disponible > 0
      AND p.fecha_vencimiento > CURRENT_TIMESTAMP
      AND d.ubicacion IS NOT NULL
      AND (p_categoria_id IS NULL OR p.categoria_id = p_categoria_id)
      AND ST_DWithin(
          d.ubicacion,
          ST_SetSRID(
              ST_MakePoint(p_longitude, p_latitude),
              4326
          )::GEOGRAPHY,
          p_radio_km * 1000
      )
    ORDER BY d.ubicacion <-> ST_SetSRID(
        ST_MakePoint(p_longitude, p_latitude),
        4326
    )::GEOGRAPHY
    LIMIT LEAST(GREATEST(p_limite, 1), 200);
$$;

-- ============================================================================
-- 13. VISTAS
-- ============================================================================

CREATE OR REPLACE VIEW vw_publicaciones_disponibles AS
SELECT
    p.id,
    p.codigo_publicacion,
    p.nombre_alimento,
    p.descripcion,
    p.cantidad_disponible,
    um.nombre AS unidad_medida,
    um.abreviatura,
    ca.nombre AS categoria,
    p.fecha_vencimiento,
    p.fecha_limite_recojo,
    d.departamento,
    d.provincia,
    d.distrito,
    d.ubicacion,
    p.donante_id,
    p.organizacion_id,
    p.created_at
FROM publicaciones p
JOIN categorias_alimento ca
  ON ca.id = p.categoria_id
JOIN unidades_medida um
  ON um.id = p.unidad_medida_id
JOIN direcciones d
  ON d.id = p.direccion_id
WHERE p.estado IN ('PUBLICADA', 'PARCIALMENTE_RESERVADA')
  AND p.cantidad_disponible > 0
  AND p.fecha_vencimiento > CURRENT_TIMESTAMP;

CREATE OR REPLACE VIEW vw_dashboard_impacto AS
SELECT
    COUNT(DISTINCT p.id)
        FILTER (WHERE p.estado <> 'BORRADOR') AS publicaciones_totales,
    COUNT(DISTINCT p.donante_id) AS donantes_participantes,
    COUNT(DISTINCT r.receptor_id) AS receptores_participantes,
    COALESCE(SUM(e.cantidad_entregada)
        FILTER (WHERE e.estado = 'ENTREGADA'), 0) AS cantidad_entregada_total,
    COALESCE(SUM(e.numero_beneficiarios)
        FILTER (WHERE e.estado = 'ENTREGADA'), 0) AS personas_beneficiadas,
    COUNT(DISTINCT d.distrito)
        FILTER (WHERE e.estado = 'ENTREGADA') AS distritos_impactados,
    COUNT(DISTINCT r.id)
        FILTER (WHERE r.estado = 'ENTREGADA') AS reservas_entregadas,
    COUNT(DISTINCT r.id)
        FILTER (WHERE r.estado = 'CANCELADA') AS reservas_canceladas
FROM publicaciones p
LEFT JOIN reservas r
  ON r.publicacion_id = p.id
LEFT JOIN entregas e
  ON e.reserva_id = r.id
LEFT JOIN direcciones d
  ON d.id = p.direccion_id;

-- ============================================================================
-- 14. ÍNDICES
-- ============================================================================

-- Usuarios y seguridad
CREATE INDEX idx_usuarios_estado
    ON usuarios(estado)
    WHERE deleted_at IS NULL;

CREATE INDEX idx_usuarios_created_at
    ON usuarios(created_at DESC);

CREATE INDEX idx_usuario_roles_rol
    ON usuario_roles(rol_id);

CREATE INDEX idx_refresh_tokens_usuario_activo
    ON refresh_tokens(usuario_id, expira_at)
    WHERE revocado = FALSE;

CREATE INDEX idx_tokens_seguridad_usuario_tipo
    ON tokens_seguridad(usuario_id, tipo, expira_at)
    WHERE usado = FALSE;

-- Organizaciones
CREATE INDEX idx_organizaciones_tipo_estado
    ON organizaciones(tipo_organizacion_id, estado_validacion)
    WHERE deleted_at IS NULL;

CREATE INDEX idx_organizaciones_estado
    ON organizaciones(estado_validacion)
    WHERE deleted_at IS NULL;

CREATE INDEX idx_organizaciones_razon_social_trgm
    ON organizaciones
    USING GIN (razon_social gin_trgm_ops);

CREATE INDEX idx_organizaciones_nombre_comercial_trgm
    ON organizaciones
    USING GIN (nombre_comercial gin_trgm_ops);

CREATE INDEX idx_organizacion_usuarios_usuario
    ON organizacion_usuarios(usuario_id, estado);

CREATE INDEX idx_documentos_org_estado
    ON documentos_organizacion(organizacion_id, estado_validacion);

-- Direcciones y geolocalización
CREATE INDEX idx_direcciones_usuario
    ON direcciones(usuario_id)
    WHERE usuario_id IS NOT NULL AND activa = TRUE;

CREATE INDEX idx_direcciones_organizacion
    ON direcciones(organizacion_id)
    WHERE organizacion_id IS NOT NULL AND activa = TRUE;

CREATE INDEX idx_direcciones_distrito
    ON direcciones(distrito)
    WHERE activa = TRUE;

CREATE INDEX idx_direcciones_ubicacion_gist
    ON direcciones
    USING GIST (ubicacion);

-- Publicaciones
CREATE INDEX idx_publicaciones_donante_estado
    ON publicaciones(donante_id, estado, created_at DESC);

CREATE INDEX idx_publicaciones_organizacion_estado
    ON publicaciones(organizacion_id, estado, created_at DESC)
    WHERE organizacion_id IS NOT NULL;

CREATE INDEX idx_publicaciones_categoria_estado
    ON publicaciones(categoria_id, estado, fecha_vencimiento);

CREATE INDEX idx_publicaciones_disponibles
    ON publicaciones(fecha_vencimiento, cantidad_disponible DESC)
    WHERE estado IN ('PUBLICADA', 'PARCIALMENTE_RESERVADA')
      AND cantidad_disponible > 0;

CREATE INDEX idx_publicaciones_proximas_vencer
    ON publicaciones(fecha_vencimiento)
    WHERE estado IN ('PUBLICADA', 'PARCIALMENTE_RESERVADA', 'RESERVADA');

CREATE INDEX idx_publicaciones_search_vector
    ON publicaciones
    USING GIN (search_vector);

CREATE INDEX idx_publicaciones_nombre_trgm
    ON publicaciones
    USING GIN (nombre_alimento gin_trgm_ops);

CREATE INDEX idx_publicacion_imagenes_publicacion_orden
    ON publicacion_imagenes(publicacion_id, orden);

-- Solicitudes
CREATE INDEX idx_solicitudes_publicacion_estado
    ON solicitudes_donacion(publicacion_id, estado, fecha_solicitud DESC);

CREATE INDEX idx_solicitudes_receptor_estado
    ON solicitudes_donacion(receptor_id, estado, fecha_solicitud DESC);

CREATE INDEX idx_solicitudes_pendientes_expiracion
    ON solicitudes_donacion(expires_at)
    WHERE estado = 'PENDIENTE';

CREATE INDEX idx_solicitudes_organizacion_receptora
    ON solicitudes_donacion(organizacion_receptora_id, estado)
    WHERE organizacion_receptora_id IS NOT NULL;

-- Reservas
CREATE INDEX idx_reservas_donante_estado
    ON reservas(donante_id, estado, fecha_reserva DESC);

CREATE INDEX idx_reservas_receptor_estado
    ON reservas(receptor_id, estado, fecha_reserva DESC);

CREATE INDEX idx_reservas_publicacion_estado
    ON reservas(publicacion_id, estado);

CREATE INDEX idx_reservas_recojo_programado
    ON reservas(fecha_programada_recojo)
    WHERE estado IN ('CONFIRMADA', 'LISTA_PARA_RECOJO', 'EN_PROCESO');

CREATE UNIQUE INDEX uq_reservas_qr_token
    ON reservas(qr_token)
    WHERE qr_token IS NOT NULL;

-- Entregas
CREATE INDEX idx_entregas_estado_fecha
    ON entregas(estado, fecha_entrega DESC);

CREATE INDEX idx_entregas_pendientes_confirmacion
    ON entregas(created_at)
    WHERE estado IN ('PENDIENTE', 'PARCIALMENTE_CONFIRMADA');

-- Notificaciones y dispositivos
CREATE INDEX idx_notificaciones_usuario_fecha
    ON notificaciones(usuario_id, created_at DESC);

CREATE INDEX idx_notificaciones_no_leidas
    ON notificaciones(usuario_id, created_at DESC)
    WHERE leida = FALSE;

CREATE INDEX idx_notificaciones_pendientes_envio
    ON notificaciones(canal, created_at)
    WHERE enviada = FALSE;

CREATE INDEX idx_dispositivos_usuario_activos
    ON dispositivos_usuario(usuario_id, plataforma)
    WHERE activo = TRUE;

-- Valoraciones e incidencias
CREATE INDEX idx_valoraciones_evaluado
    ON valoraciones(evaluado_id, created_at DESC);

CREATE INDEX idx_incidencias_estado_prioridad
    ON incidencias(estado, prioridad, created_at DESC);

CREATE INDEX idx_incidencias_reportado_por
    ON incidencias(reportado_por, created_at DESC);

-- Auditoría
CREATE INDEX idx_auditoria_fecha
    ON auditoria(created_at DESC);

CREATE INDEX idx_auditoria_usuario_fecha
    ON auditoria(usuario_id, created_at DESC)
    WHERE usuario_id IS NOT NULL;

CREATE INDEX idx_auditoria_entidad
    ON auditoria(entidad, entidad_id, created_at DESC);

CREATE INDEX idx_auditoria_correlation_id
    ON auditoria(correlation_id)
    WHERE correlation_id IS NOT NULL;

CREATE INDEX idx_auditoria_accion_resultado
    ON auditoria(accion, resultado, created_at DESC);

-- Índices JSONB opcionales para búsquedas intensivas de auditoría:
-- CREATE INDEX idx_auditoria_valor_anterior_gin
--     ON auditoria USING GIN (valor_anterior);
-- CREATE INDEX idx_auditoria_valor_nuevo_gin
--     ON auditoria USING GIN (valor_nuevo);

-- ============================================================================
-- 15. DATOS INICIALES
-- ============================================================================

INSERT INTO roles (codigo, nombre, descripcion)
VALUES
    ('ADMIN', 'Administrador', 'Acceso total al panel administrativo'),
    ('MODERADOR', 'Moderador', 'Valida organizaciones, publicaciones e incidencias'),
    ('DONANTE', 'Donante', 'Publica y entrega alimentos'),
    ('RECEPTOR', 'Receptor', 'Solicita y recibe alimentos');

INSERT INTO tipos_organizacion (codigo, nombre, tipo_actor)
VALUES
    ('RESTAURANTE', 'Restaurante', 'DONANTE'),
    ('PANADERIA', 'Panadería', 'DONANTE'),
    ('SUPERMERCADO', 'Supermercado', 'DONANTE'),
    ('HOTEL', 'Hotel', 'DONANTE'),
    ('EVENTO', 'Organizador de eventos', 'DONANTE'),
    ('EMPRESA', 'Empresa', 'DONANTE'),
    ('OLLA_COMUN', 'Olla común', 'RECEPTOR'),
    ('ALBERGUE', 'Albergue', 'RECEPTOR'),
    ('COMEDOR_POPULAR', 'Comedor popular', 'RECEPTOR'),
    ('ORGANIZACION_SOCIAL', 'Organización social', 'RECEPTOR'),
    ('FUNDACION', 'Fundación', 'RECEPTOR'),
    ('OTRA', 'Otra organización', 'AMBOS');

INSERT INTO categorias_alimento (
    codigo,
    nombre,
    descripcion,
    requiere_refrigeracion,
    horas_alerta_vencimiento
)
VALUES
    ('PANADERIA', 'Panadería', 'Pan, pasteles y productos horneados', FALSE, 8),
    ('FRUTAS', 'Frutas', 'Frutas frescas', FALSE, 24),
    ('VERDURAS', 'Verduras', 'Verduras y hortalizas', FALSE, 24),
    ('LACTEOS', 'Lácteos', 'Leche, quesos, yogures y derivados', TRUE, 6),
    ('ABARROTES', 'Abarrotes', 'Productos envasados y no perecibles', FALSE, 72),
    ('COMIDA_PREPARADA', 'Comida preparada', 'Alimentos cocinados y porciones preparadas', TRUE, 2),
    ('BEBIDAS', 'Bebidas', 'Bebidas no alcohólicas', FALSE, 24),
    ('CONGELADOS', 'Congelados', 'Productos que requieren congelación', TRUE, 4),
    ('CARNES', 'Carnes', 'Carnes y productos cárnicos', TRUE, 4),
    ('OTROS', 'Otros', 'Otros alimentos permitidos', FALSE, 24);

INSERT INTO unidades_medida (
    codigo,
    nombre,
    abreviatura,
    permite_decimales
)
VALUES
    ('KG', 'Kilogramos', 'kg', TRUE),
    ('G', 'Gramos', 'g', TRUE),
    ('L', 'Litros', 'L', TRUE),
    ('ML', 'Mililitros', 'ml', TRUE),
    ('UNIDAD', 'Unidades', 'und', FALSE),
    ('CAJA', 'Cajas', 'caja', FALSE),
    ('PORCION', 'Porciones', 'porc.', FALSE),
    ('PAQUETE', 'Paquetes', 'paq.', FALSE),
    ('BANDEJA', 'Bandejas', 'band.', FALSE);

INSERT INTO configuracion_sistema (
    clave,
    valor,
    descripcion,
    tipo_dato
)
VALUES
    ('SOLICITUD_EXPIRACION_MINUTOS', '30',
     'Tiempo de vigencia de una solicitud pendiente', 'INTEGER'),
    ('RADIO_BUSQUEDA_DEFAULT_KM', '10',
     'Radio predeterminado para buscar donaciones cercanas', 'DECIMAL'),
    ('MAX_IMAGENES_PUBLICACION', '5',
     'Cantidad máxima de imágenes por publicación', 'INTEGER'),
    ('HORAS_VIGENCIA_QR', '24',
     'Vigencia máxima de un código QR de reserva', 'INTEGER');

-- ============================================================================
-- 16. PERMISOS RECOMENDADOS
-- ============================================================================
-- Cree un usuario exclusivo para la aplicación y asigne los permisos:
--
-- CREATE USER foodlink_app WITH PASSWORD 'CAMBIAR_PASSWORD';
-- GRANT USAGE ON SCHEMA foodlink TO foodlink_app;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA foodlink TO foodlink_app;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA foodlink TO foodlink_app;
-- GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA foodlink TO foodlink_app;
--
-- ALTER DEFAULT PRIVILEGES IN SCHEMA foodlink
-- GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO foodlink_app;
--
-- ALTER DEFAULT PRIVILEGES IN SCHEMA foodlink
-- GRANT USAGE, SELECT ON SEQUENCES TO foodlink_app;
--
-- ALTER DEFAULT PRIVILEGES IN SCHEMA foodlink
-- GRANT EXECUTE ON FUNCTIONS TO foodlink_app;

COMMIT;

-- ============================================================================
-- EJEMPLOS DE USO
-- ============================================================================
--
-- 1. Buscar publicaciones cercanas:
-- SELECT *
-- FROM foodlink.fn_buscar_publicaciones_cercanas(
--     -12.046374,
--     -77.042793,
--     10,
--     NULL,
--     50
-- );
--
-- 2. Crear una solicitud:
-- SELECT foodlink.fn_crear_solicitud(
--     'UUID_PUBLICACION',
--     'UUID_RECEPTOR',
--     NULL,
--     5.00,
--     'Solicitamos alimentos para 20 personas'
-- );
--
-- 3. Aprobar una solicitud:
-- SELECT foodlink.fn_aprobar_solicitud(
--     'UUID_SOLICITUD',
--     'UUID_DONANTE',
--     CURRENT_TIMESTAMP + INTERVAL '2 hours'
-- );
--
-- 4. Confirmar entrega por el donante:
-- SELECT foodlink.fn_confirmar_entrega(
--     'UUID_RESERVA',
--     'UUID_DONANTE',
--     10.00,
--     25,
--     'Entrega realizada en buenas condiciones'
-- );
--
-- 5. Confirmar recepción por el receptor:
-- SELECT foodlink.fn_confirmar_entrega(
--     'UUID_RESERVA',
--     'UUID_RECEPTOR'
-- );
--
-- 6. Ejecutar tarea de vencimientos:
-- SELECT foodlink.fn_marcar_publicaciones_vencidas();
--
-- En Spring Boot, fn_marcar_publicaciones_vencidas() puede ejecutarse
-- mediante @Scheduled cada 10 minutos.
-- ============================================================================
