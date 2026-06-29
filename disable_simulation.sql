-- disable_simulation.sql
-- Ejecuta este script en el editor SQL de Supabase (SQL Editor) 
-- para desactivar la simulación automática y permitir la evaluación manual por el Administrador.

-- 1. Eliminar el trigger que intercepta el estado 'recibido_comite'
DROP TRIGGER IF EXISTS trg_solicitud_comite ON solicitudes_credito;

-- (Opcional) Si en el futuro deseas reactivar la simulación automática,
-- puedes volver a ejecutar la definición del trigger original de 02_triggers.sql:
/*
CREATE OR REPLACE TRIGGER trg_solicitud_comite
BEFORE INSERT OR UPDATE OF estado ON solicitudes_credito
FOR EACH ROW
WHEN (NEW.estado = 'recibido_comite')
EXECUTE FUNCTION fn_simular_decision_comite();
*/
