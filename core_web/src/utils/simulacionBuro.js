/**
 * Simulación determinista de buró según el último dígito del DNI.
 * Misma regla en Flutter y portal web (ENUNCIADOS 30 casos — flujo móvil).
 */

export function ultimoDigitoDni(dni) {
  const doc = String(dni ?? '').replace(/\D/g, '')
  if (!doc) return 0
  return parseInt(doc.charAt(doc.length - 1), 10) || 0
}

export function penultimoDigitoDni(dni) {
  const doc = String(dni ?? '').replace(/\D/g, '')
  if (doc.length < 2) return 0
  return parseInt(doc.charAt(doc.length - 2), 10) || 0
}

function interpretacion({ calificacion, entidades, deudaTotal, diasMora, bloqueaFlujo, motivoBloqueo }) {
  if (bloqueaFlujo) {
    return `RECHAZO AUTOMÁTICO: ${motivoBloqueo ?? 'Cliente en lista de inhabilitados'}. No puede continuar con la solicitud de crédito.`
  }
  if (diasMora === 0 && entidades <= 1) {
    return `Cliente con historial limpio en ${entidades} entidad(es). Deuda total S/ ${deudaTotal.toFixed(0)}. Sin mora histórica. Recomendación: proceder con la evaluación.`
  }
  if (diasMora > 0 && diasMora <= 30) {
    return `Cliente con ${entidades} entidades activas y ${diasMora} días de mora. Deuda total S/ ${deudaTotal.toFixed(0)}. Calificación ${calificacion}. Recomendación: evaluar con cautela.`
  }
  return `Cliente con historial negativo (${calificacion}). Mora máxima de ${diasMora} días. Deuda total S/ ${deudaTotal.toFixed(0)}. Recomendación: someter a comité especial.`
}

export function aptoBuroDesdeResultado(resultado) {
  if (resultado.bloqueaFlujo || resultado.enListaNegra) return 'bloqueado'
  if (resultado.calificacionSbs === 'Normal') return 'apto'
  if (resultado.calificacionSbs === 'CPP') return 'observado'
  return 'no_apto'
}

export function simularBuroPorDni(dni) {
  const ultimo = ultimoDigitoDni(dni)
  const penultimo = penultimoDigitoDni(dni)

  let calificacion
  let entidades
  let deudaTotal
  let mayorDeuda
  let diasMora
  let enListaNegra = false
  let bloqueaFlujo = false
  let motivoBloqueo = null

  switch (ultimo) {
    case 0:
    case 1:
      calificacion = 'Normal'
      entidades = 1
      deudaTotal = ultimo === 0 ? 1200 : 1500
      mayorDeuda = ultimo === 0 ? 800 : 1000
      diasMora = 0
      break
    case 4:
      calificacion = 'Perdida'
      entidades = 4
      deudaTotal = 50000
      mayorDeuda = 35000
      diasMora = 120
      enListaNegra = true
      bloqueaFlujo = true
      motivoBloqueo = 'Cliente registrado en lista de inhabilitados SBS'
      break
    case 6:
      if (penultimo % 2 === 0) {
        calificacion = 'Normal'
        entidades = 1
        deudaTotal = 2000
        mayorDeuda = 1500
        diasMora = 0
      } else {
        calificacion = 'Deficiente'
        entidades = 3
        deudaTotal = 15000
        mayorDeuda = 10000
        diasMora = 45
      }
      break
    case 8:
      calificacion = 'CPP'
      entidades = 2
      deudaTotal = 8500
      mayorDeuda = 5000
      diasMora = 18
      break
    default:
      calificacion = 'Dudoso'
      entidades = 3
      deudaTotal = 25000
      mayorDeuda = 18000
      diasMora = 90
  }

  const interpretacionTexto = interpretacion({
    calificacion,
    entidades,
    deudaTotal,
    diasMora,
    bloqueaFlujo,
    motivoBloqueo,
  })

  const base = {
    calificacionSbs: calificacion,
    entidadesConDeuda: entidades,
    deudaTotalPen: deudaTotal,
    mayorDeuda,
    diasMayorMora: diasMora,
    enListaNegra,
    bloqueaFlujo,
    motivoBloqueo,
    interpretacion: interpretacionTexto,
  }

  return {
    ...base,
    aptoBuro: aptoBuroDesdeResultado(base),
  }
}
