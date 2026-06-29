-- 04_admin_profile.sql
-- Habilita el rol administrador y siembra solicitudes de prueba iniciadas por clientes

-- 1. Modificar restricción CHECK en asesores_negocio para incluir el rol 'administrador'
ALTER TABLE asesores_negocio DROP CONSTRAINT IF EXISTS asesores_negocio_perfil_check;
ALTER TABLE asesores_negocio ADD CONSTRAINT asesores_negocio_perfil_check 
    CHECK (perfil IN ('operador', 'jefe_unidad', 'administrador'));

-- 2. Insertar Administrador de Prueba
INSERT INTO asesores_negocio (id, user_id, nombres, apellidos, codigo_empleado, agencia_id, perfil)
VALUES (
    'a9999999-9999-9999-9999-999999999999',
    NULL, -- Reemplazar con el UUID del usuario admin en auth.users si se desea usar inicio oficial
    'Carlos Admin',
    'Huaman Prado',
    'AD-2024-001',
    1,
    'administrador'
) ON CONFLICT (codigo_empleado) DO NOTHING;

-- 3. Crear solicitud de prueba iniciada directamente por el cliente (asesor_id es NULL)
INSERT INTO solicitudes_credito (
    id,
    numero_expediente,
    asesor_id,
    agencia_id,
    cliente_id,
    tipo_negocio,
    nombre_negocio,
    antiguedad_negocio_meses,
    ingresos_estimados,
    gastos_mensuales,
    patrimonio_estimado,
    monto_solicitado,
    plazo_meses,
    moneda,
    tipo_cuota,
    garantia,
    destino_credito,
    cuota_estimada,
    tea_referencial,
    estado
) VALUES (
    's7777777-7777-7777-7777-777777777777',
    'EXP-CLIENTE-999',
    NULL, -- Solicitud enviada directamente por cliente, aún no atendida por ningún operador
    1,
    'c2222222-2222-2222-2222-222222222222', -- Juan Alberto Perez Quispe
    'Comercio',
    'Minimarket Don Juan',
    24,
    4500.00,
    1500.00,
    12000.00,
    8500.00,
    12,
    'PEN',
    'mensual',
    'sin_garantia',
    'Compra de mercadería y activos para campaña navideña',
    795.00,
    38.50,
    'solicitada_cliente'
) ON CONFLICT (id) DO NOTHING;
