/** Modo de interacción del comité según el estado del expediente */
export function modoExpedienteComite(estado) {
  if (estado === 'recibido_comite') return 'atender'
  if (estado === 'en_evaluacion') return 'continuar'
  return 'detalle'
}

export function etiquetaBotonBandeja(estado) {
  if (estado === 'recibido_comite') return 'Atender expediente'
  if (estado === 'en_evaluacion') return 'Continuar evaluación'
  return 'Ver detalles'
}

export function puedeModificarComite(estado) {
  return estado === 'recibido_comite' || estado === 'en_evaluacion'
}

export function claseBotonBandeja(estado) {
  return puedeModificarComite(estado) ? 'btn btn-primary btn-sm' : 'btn btn-secondary btn-sm'
}
