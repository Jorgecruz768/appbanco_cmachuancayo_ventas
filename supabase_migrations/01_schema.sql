-- 01_schema.sql
-- Migración inicial para crear el esquema de Caja Huancayo - Ventas

-- Habilitar extensión UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Asesores de Negocio
CREATE TABLE asesores_negocio (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE,
    nombres TEXT NOT NULL,
    apellidos TEXT NOT NULL,
    codigo_empleado TEXT UNIQUE NOT NULL,
    agencia_id INTEGER NOT NULL DEFAULT 1,
    perfil TEXT NOT NULL CHECK (perfil IN ('operador', 'jefe_unidad')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2. Clientes
CREATE TABLE clientes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_documento TEXT UNIQUE NOT NULL,
    tipo_documento TEXT NOT NULL DEFAULT 'DNI',
    nombres TEXT NOT NULL,
    apellidos TEXT NOT NULL,
    fecha_nacimiento DATE,
    estado_civil TEXT,
    telefono TEXT,
    email TEXT,
    direccion TEXT,
    tipo_negocio TEXT,
    nombre_negocio TEXT,
    antiguedad_negocio_meses INTEGER,
    ingresos_estimados NUMERIC(12,2) DEFAULT 0.00,
    calificacion_sbs TEXT DEFAULT 'Normal',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Cartera Diaria (Visitas programadas)
CREATE TABLE cartera_diaria (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asesor_id UUID REFERENCES asesores_negocio(id) ON DELETE CASCADE,
    cliente_id UUID REFERENCES clientes(id) ON DELETE CASCADE,
    tipo_gestion TEXT NOT NULL, -- RENOVACION, AMPLIACION, NUEVA_SOLICITUD, SEGUIMIENTO, RECUPERACION_MORA, DESERTOR
    prioridad TEXT NOT NULL DEFAULT 'media', -- baja, media, alta
    score_prioridad INTEGER DEFAULT 0,
    estado_visita TEXT NOT NULL DEFAULT 'pendiente', -- pendiente, visitado
    fecha_asignacion DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 4. Créditos (Historial y activos)
CREATE TABLE creditos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    cliente_id UUID REFERENCES clientes(id) ON DELETE CASCADE,
    asesor_id UUID REFERENCES asesores_negocio(id) ON DELETE SET NULL,
    producto TEXT NOT NULL,
    monto_desembolsado NUMERIC(12,2) NOT NULL,
    plazo_meses INTEGER NOT NULL,
    tea NUMERIC(5,2) NOT NULL,
    estado TEXT NOT NULL, -- vigente, vencido, pagado
    cuotas_pagadas INTEGER NOT NULL DEFAULT 0,
    cuotas_total INTEGER NOT NULL,
    dias_mora INTEGER NOT NULL DEFAULT 0,
    fecha_desembolso DATE,
    saldo_actual NUMERIC(12,2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 5. Créditos Preaprobados (Ofertas comerciales)
CREATE TABLE creditos_preaprobados (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    cliente_id UUID REFERENCES clientes(id) ON DELETE CASCADE,
    monto_maximo NUMERIC(12,2) NOT NULL,
    plazo_sugerido_meses INTEGER NOT NULL,
    tea_referencial NUMERIC(5,2) NOT NULL,
    score_confianza INTEGER NOT NULL DEFAULT 100,
    fecha_vencimiento DATE NOT NULL,
    vigente BOOLEAN DEFAULT true NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 6. Solicitudes de Crédito
CREATE TABLE solicitudes_credito (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_expediente TEXT UNIQUE NOT NULL,
    asesor_id UUID REFERENCES asesores_negocio(id) ON DELETE SET NULL,
    agencia_id INTEGER NOT NULL DEFAULT 1,
    cliente_id UUID REFERENCES clientes(id) ON DELETE SET NULL,
    tipo_negocio TEXT,
    nombre_negocio TEXT,
    antiguedad_negocio_meses INTEGER,
    ingresos_estimados NUMERIC(12,2) DEFAULT 0.00,
    gastos_mensuales NUMERIC(12,2) DEFAULT 0.00,
    patrimonio_estimado NUMERIC(12,2) DEFAULT 0.00,
    monto_solicitado NUMERIC(12,2) NOT NULL,
    plazo_meses INTEGER NOT NULL,
    moneda TEXT NOT NULL DEFAULT 'PEN',
    tipo_cuota TEXT NOT NULL DEFAULT 'mensual',
    garantia TEXT NOT NULL DEFAULT 'sin_garantia',
    destino_credito TEXT,
    cuota_estimada NUMERIC(12,2),
    tea_referencial NUMERIC(5,2),
    estado TEXT NOT NULL DEFAULT 'borrador', -- borrador, recibido_comite, en_evaluacion, aprobado, rechazado, desembolsado
    firma_digital_url TEXT, -- Firma del cliente registrada
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 7. Documentos adjuntos a Solicitudes
CREATE TABLE solicitudes_documentos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    solicitud_id UUID REFERENCES solicitudes_credito(id) ON DELETE CASCADE,
    tipo_documento TEXT NOT NULL, -- dni_anverso, dni_reverso, foto_negocio, foto_visita, ruc, recibo_servicios
    storage_url TEXT NOT NULL,
    tamanio_kb INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 8. Consultas de Buró de Crédito
CREATE TABLE consultas_buro (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asesor_id UUID REFERENCES asesores_negocio(id) ON DELETE SET NULL,
    cliente_id UUID REFERENCES clientes(id) ON DELETE CASCADE,
    solicitud_id UUID REFERENCES solicitudes_credito(id) ON DELETE SET NULL,
    dni_consultado TEXT NOT NULL,
    calificacion_sbs TEXT NOT NULL DEFAULT 'Normal',
    entidades_con_deuda INTEGER DEFAULT 0,
    deuda_total_pen NUMERIC(12,2) DEFAULT 0.00,
    mayor_deuda NUMERIC(12,2) DEFAULT 0.00,
    dias_mayor_mora INTEGER DEFAULT 0,
    firma_consentimiento_base64 TEXT,
    resultado_json JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 9. Acciones de Cobranza (Cartera Vencida)
CREATE TABLE acciones_cobranza (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asesor_id UUID REFERENCES asesores_negocio(id) ON DELETE SET NULL,
    cliente_id UUID REFERENCES clientes(id) ON DELETE CASCADE,
    credito_id UUID REFERENCES creditos(id) ON DELETE CASCADE,
    tipo_gestion TEXT NOT NULL,
    resultado TEXT NOT NULL,
    monto_pagado NUMERIC(12,2),
    fecha_compromiso DATE,
    monto_compromiso NUMERIC(12,2),
    observaciones TEXT,
    timestamp_gestion TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Crear Índices para optimizar consultas frecuentes
CREATE INDEX idx_cartera_fecha ON cartera_diaria(fecha_asignacion);
CREATE INDEX idx_cartera_asesor ON cartera_diaria(asesor_id);
CREATE INDEX idx_solicitudes_asesor ON solicitudes_credito(asesor_id);
CREATE INDEX idx_solicitudes_cliente ON solicitudes_credito(cliente_id);
CREATE INDEX idx_creditos_cliente ON creditos(cliente_id);
CREATE INDEX idx_preaprobados_cliente ON creditos_preaprobados(cliente_id);
CREATE INDEX idx_documentos_solicitud ON solicitudes_documentos(solicitud_id);
CREATE INDEX idx_buro_solicitud ON consultas_buro(solicitud_id);
