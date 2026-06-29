-- 05_prioridad_ubicacion_visita.sql
-- Prioridad operador, ubicación del cliente y confirmación de visita en solicitudes

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS prioridad_etiqueta TEXT NOT NULL DEFAULT 'normal'
    CHECK (prioridad_etiqueta IN ('normal', 'media', 'alta'));

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS direccion_visita TEXT;

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS latitud DOUBLE PRECISION;

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS longitud DOUBLE PRECISION;

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS visita_confirmada BOOLEAN;

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS visita_confirmada_at TIMESTAMP WITH TIME ZONE;

ALTER TABLE solicitudes_credito
  ADD COLUMN IF NOT EXISTS motivo_cierre_visita TEXT;

-- Índice para bandeja de operador por prioridad
CREATE INDEX IF NOT EXISTS idx_solicitudes_prioridad
  ON solicitudes_credito (prioridad_etiqueta, estado);

COMMENT ON COLUMN solicitudes_credito.prioridad_etiqueta IS 'Etiqueta del operador: normal, media, alta';
COMMENT ON COLUMN solicitudes_credito.direccion_visita IS 'Dirección de visita registrada por el cliente';
COMMENT ON COLUMN solicitudes_credito.latitud IS 'Latitud GPS al momento de la solicitud del cliente';
COMMENT ON COLUMN solicitudes_credito.longitud IS 'Longitud GPS al momento de la solicitud del cliente';
COMMENT ON COLUMN solicitudes_credito.visita_confirmada IS 'true=reunión exitosa, false=cierre por no reunión, null=pendiente';
COMMENT ON COLUMN solicitudes_credito.motivo_cierre_visita IS 'Motivo cuando visita_confirmada=false';
