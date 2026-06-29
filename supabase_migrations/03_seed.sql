-- 03_seed.sql
-- Datos iniciales de prueba para poblar la base de datos de Caja Huancayo - Ventas

-- 1. Asesor de Negocios de Prueba (Template)
-- NOTA: El campo user_id debe ser actualizado con el ID real del usuario en auth.users
INSERT INTO asesores_negocio (id, user_id, nombres, apellidos, codigo_empleado, agencia_id, perfil)
VALUES (
    'a1111111-1111-1111-1111-111111111111', 
    NULL, -- Reemplazar con el UUID de la tabla auth.users al registrarse
    'Jorge', 
    'Cruz', 
    'OC-2024-081', 
    1, 
    'operador'
) ON CONFLICT (codigo_empleado) DO NOTHING;

-- 2. Clientes de Prueba
-- Cliente Apto (Normal, con Oferta Preaprobada y buen historial)
INSERT INTO clientes (id, numero_documento, tipo_documento, nombres, apellidos, fecha_nacimiento, estado_civil, telefono, email, direccion, tipo_negocio, nombre_negocio, antiguedad_negocio_meses, ingresos_estimados, calificacion_sbs)
VALUES (
    'c2222222-2222-2222-2222-222222222222',
    '44444441',
    'DNI',
    'Juan Alberto',
    'Perez Quispe',
    '1985-05-15',
    'Casado',
    '987654321',
    'juan.perez@email.com',
    'Av. Real 450, Huancayo',
    'Comercio',
    'Minimarket Don Juan',
    24,
    4500.00,
    'Normal'
) ON CONFLICT (numero_documento) DO NOTHING;

-- Cliente en Observación (CPP, con Mora histórica)
INSERT INTO clientes (id, numero_documento, tipo_documento, nombres, apellidos, fecha_nacimiento, estado_civil, telefono, email, direccion, tipo_negocio, nombre_negocio, antiguedad_negocio_meses, ingresos_estimados, calificacion_sbs)
VALUES (
    'c3333333-3333-3333-3333-333333333333',
    '44444447',
    'DNI',
    'Maria Elena',
    'Gomez Flores',
    '1990-09-20',
    'Soltero',
    '912345678',
    'maria.gomez@email.com',
    'Jr. Ancash 120, El Tambo',
    'Servicios',
    'Salon de Belleza Spa Estilo',
    12,
    3000.00,
    'CPP'
) ON CONFLICT (numero_documento) DO NOTHING;

-- Cliente Bloqueado (En lista negra)
INSERT INTO clientes (id, numero_documento, tipo_documento, nombres, apellidos, fecha_nacimiento, estado_civil, telefono, email, direccion, tipo_negocio, nombre_negocio, antiguedad_negocio_meses, ingresos_estimados, calificacion_sbs)
VALUES (
    'c4444444-4444-4444-4444-444444444444',
    '44444449',
    'DNI',
    'Carlos Manuel',
    'Torres Ramirez',
    '1978-12-05',
    'Divorciado',
    '956789012',
    'carlos.torres@email.com',
    'Av. Giraldez 890, Chilca',
    'Producción',
    'Panaderia La Espiga',
    36,
    5500.00,
    'Dudoso'
) ON CONFLICT (numero_documento) DO NOTHING;


-- 3. Cartera Diaria del Día (Asignar visitas para hoy al asesor Jorge Cruz)
INSERT INTO cartera_diaria (id, asesor_id, cliente_id, tipo_gestion, prioridad, score_prioridad, estado_visita, fecha_asignacion)
VALUES 
(
    'd5555555-5555-5555-5555-555555555555',
    'a1111111-1111-1111-1111-111111111111',
    'c2222222-2222-2222-2222-222222222222',
    'RENOVACION',
    'alta',
    95,
    'pendiente',
    CURRENT_DATE
),
(
    'd6666666-6666-6666-6666-666666666666',
    'a1111111-1111-1111-1111-111111111111',
    'c3333333-3333-3333-3333-333333333333',
    'RECUPERACION_MORA',
    'media',
    75,
    'pendiente',
    CURRENT_DATE
),
(
    'd7777777-7777-7777-7777-777777777777',
    'a1111111-1111-1111-1111-111111111111',
    'c4444444-4444-4444-4444-444444444444',
    'SEGUIMIENTO',
    'baja',
    40,
    'pendiente',
    CURRENT_DATE
)
ON CONFLICT (id) DO NOTHING;


-- 4. Historial Crediticio de los Clientes
-- Juan Perez (Buen cliente, creditos pagados y uno vigente al dia)
INSERT INTO creditos (id, cliente_id, asesor_id, producto, monto_desembolsado, plazo_meses, tea, estado, cuotas_pagadas, cuotas_total, dias_mora, fecha_desembolso, saldo_actual)
VALUES 
(
    'e8888888-8888-8888-8888-888888888888',
    'c2222222-2222-2222-2222-222222222222',
    'a1111111-1111-1111-1111-111111111111',
    'CrediNegocio Fiestas',
    5000.00,
    6,
    38.00,
    'pagado',
    6,
    6,
    0,
    '2025-06-10',
    0.00
),
(
    'e9999999-9999-9999-9999-999999999999',
    'c2222222-2222-2222-2222-222222222222',
    'a1111111-1111-1111-1111-111111111111',
    'CrediNegocio Crecimiento',
    10000.00,
    12,
    42.00,
    'vigente',
    8,
    12,
    0,
    '2025-10-15',
    3500.00
) ON CONFLICT (id) DO NOTHING;

-- Maria Gomez (Cliente con mora)
INSERT INTO creditos (id, cliente_id, asesor_id, producto, monto_desembolsado, plazo_meses, tea, estado, cuotas_pagadas, cuotas_total, dias_mora, fecha_desembolso, saldo_actual)
VALUES 
(
    'ea111111-1111-1111-1111-111111111111',
    'c3333333-3333-3333-3333-333333333333',
    'a1111111-1111-1111-1111-111111111111',
    'MicroEmpresa Comercial',
    8000.00,
    12,
    45.00,
    'vigente',
    4,
    12,
    18, -- 18 días de mora activa
    '2025-09-01',
    5600.00
) ON CONFLICT (id) DO NOTHING;


-- 5. Ofertas Preaprobadas
-- Juan Perez tiene una oferta de hasta 15,000 soles vigente
INSERT INTO creditos_preaprobados (id, cliente_id, monto_maximo, plazo_sugerido_meses, tea_referencial, score_confianza, fecha_vencimiento, vigente)
VALUES (
    'f2222222-2222-2222-2222-222222222222',
    'c2222222-2222-2222-2222-222222222222',
    15000.00,
    18,
    38.50,
    98,
    CURRENT_DATE + INTERVAL '30 days',
    true
) ON CONFLICT (id) DO NOTHING;
