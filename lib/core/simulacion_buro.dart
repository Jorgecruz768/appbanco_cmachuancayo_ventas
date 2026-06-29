/// Simulación determinista de buró según el último dígito del DNI.
/// Misma regla en Flutter y portal web (ENUNCIADOS 30 casos — flujo móvil).
class SimulacionBuroResult {
  final String calificacionSbs;
  final int entidadesConDeuda;
  final double deudaTotalPen;
  final double mayorDeuda;
  final int diasMayorMora;
  final bool enListaNegra;
  final bool bloqueaFlujo;
  final String? motivoBloqueo;
  final String interpretacion;

  const SimulacionBuroResult({
    required this.calificacionSbs,
    required this.entidadesConDeuda,
    required this.deudaTotalPen,
    required this.mayorDeuda,
    required this.diasMayorMora,
    required this.enListaNegra,
    required this.bloqueaFlujo,
    this.motivoBloqueo,
    required this.interpretacion,
  });

  Map<String, dynamic> toResultadoJson() => {
        'calificacion': calificacionSbs,
        'entidades': entidadesConDeuda,
        'deuda_total': deudaTotalPen,
        'mayor_deuda': mayorDeuda,
        'dias_mora': diasMayorMora,
        'en_lista_negra': enListaNegra,
        'bloquea_flujo': bloqueaFlujo,
        if (motivoBloqueo != null) 'motivo_bloqueo': motivoBloqueo,
        'fuente': 'simulado',
      };
}

/// Extrae el último dígito numérico del documento (8 dígitos DNI).
int ultimoDigitoDni(String dni) {
  final doc = dni.replaceAll(RegExp(r'\D'), '');
  if (doc.isEmpty) return 0;
  return int.tryParse(doc[doc.length - 1]) ?? 0;
}

int penultimoDigitoDni(String dni) {
  final doc = dni.replaceAll(RegExp(r'\D'), '');
  if (doc.length < 2) return 0;
  return int.tryParse(doc[doc.length - 2]) ?? 0;
}

SimulacionBuroResult simularBuroPorDni(String dni) {
  final ultimo = ultimoDigitoDni(dni);
  final penultimo = penultimoDigitoDni(dni);

  late String calificacion;
  late int entidades;
  late double deudaTotal;
  late double mayorDeuda;
  late int diasMora;
  var enListaNegra = false;
  var bloqueaFlujo = false;
  String? motivoBloqueo;

  switch (ultimo) {
    case 0:
    case 1:
      calificacion = 'Normal';
      entidades = 1;
      deudaTotal = ultimo == 0 ? 1200 : 1500;
      mayorDeuda = ultimo == 0 ? 800 : 1000;
      diasMora = 0;
      break;
    case 4:
      calificacion = 'Perdida';
      entidades = 4;
      deudaTotal = 50000;
      mayorDeuda = 35000;
      diasMora = 120;
      break;
    case 6:
      if (penultimo.isEven) {
        calificacion = 'Normal';
        entidades = 1;
        deudaTotal = 2000;
        mayorDeuda = 1500;
        diasMora = 0;
      } else {
        calificacion = 'Deficiente';
        entidades = 3;
        deudaTotal = 15000;
        mayorDeuda = 10000;
        diasMora = 45;
      }
      break;
    case 8:
      calificacion = 'CPP';
      entidades = 2;
      deudaTotal = 8500;
      mayorDeuda = 5000;
      diasMora = 18;
      break;
    default:
      // 2, 3, 5, 7, 9 → Dudoso con mora alta
      calificacion = 'Dudoso';
      entidades = 3;
      deudaTotal = 25000;
      mayorDeuda = 18000;
      diasMora = 90;
  }

  final interpretacion = _interpretacion(
    calificacion: calificacion,
    entidades: entidades,
    deudaTotal: deudaTotal,
    diasMora: diasMora,
    bloqueaFlujo: bloqueaFlujo,
    motivoBloqueo: motivoBloqueo,
  );

  return SimulacionBuroResult(
    calificacionSbs: calificacion,
    entidadesConDeuda: entidades,
    deudaTotalPen: deudaTotal,
    mayorDeuda: mayorDeuda,
    diasMayorMora: diasMora,
    enListaNegra: enListaNegra,
    bloqueaFlujo: bloqueaFlujo,
    motivoBloqueo: motivoBloqueo,
    interpretacion: interpretacion,
  );
}

String _interpretacion({
  required String calificacion,
  required int entidades,
  required double deudaTotal,
  required int diasMora,
  required bool bloqueaFlujo,
  String? motivoBloqueo,
}) {
  if (bloqueaFlujo) {
    return 'RECHAZO AUTOMÁTICO: ${motivoBloqueo ?? 'Cliente en lista de inhabilitados'}. '
        'No puede continuar con la solicitud de crédito.';
  }
  if (diasMora == 0 && entidades <= 1) {
    return 'Cliente con historial limpio en $entidades entidad(es). '
        'Deuda total S/. ${deudaTotal.toStringAsFixed(0)}. '
        'Sin mora histórica. Recomendación: proceder con la evaluación.';
  }
  if (diasMora > 0 && diasMora <= 30) {
    return 'Cliente con $entidades entidades activas y $diasMora días de mora. '
        'Deuda total S/. ${deudaTotal.toStringAsFixed(0)}. '
        'Calificación $calificacion. Recomendación: evaluar con cautela.';
  }
  return 'Cliente con historial negativo ($calificacion). '
      'Mora máxima de $diasMora días. Deuda total S/. ${deudaTotal.toStringAsFixed(0)}. '
      'Recomendación: someter a comité especial.';
}
