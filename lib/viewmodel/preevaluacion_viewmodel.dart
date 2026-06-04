import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PreAprobado {
  final String id;
  final double montoMaximo;
  final int plazoSugeridoMeses;
  final double teaReferencial;
  final int scoreConfianza;
  final String fechaVencimiento;
  final int diasRestantes;

  PreAprobado({
    required this.id,
    required this.montoMaximo,
    required this.plazoSugeridoMeses,
    required this.teaReferencial,
    required this.scoreConfianza,
    required this.fechaVencimiento,
    required this.diasRestantes,
  });
}

class PreEvaluacionViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // --- Estado formulario prospecto ---
  String documento = '';
  String nombres = '';
  String apellidos = '';
  String tipoNegocio = 'Comercio';
  double ingresosEstimados = 0;
  double montoSolicitado = 5000;
  String destinoCredito = '';

  // --- Resultado pre-evaluación ---
  String? resultadoCalificacion; // APTO / REVISAR / NO_PROCEDE
  String? motivoResultado;
  bool isLoadingEvaluacion = false;

  // --- Preaprobados ---
  List<PreAprobado> preaprobados = [];
  bool isLoadingPreaprobados = false;
  String? errorMensaje;

  final List<String> tiposNegocio = [
    'Comercio',
    'Servicios',
    'Producción',
    'Agropecuario',
  ];

  Future<void> cargarPreaprobados(String clienteId) async {
    isLoadingPreaprobados = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final hoy = DateTime.now().toIso8601String().substring(0, 10);

      final response = await _supabase
          .from('creditos_preaprobados')
          .select()
          .eq('cliente_id', clienteId)
          .eq('vigente', true)
          .gte('fecha_vencimiento', hoy)
          .order('score_confianza', ascending: false);

      preaprobados = (response as List).map((p) {
        final fechaVenc = DateTime.parse(p['fecha_vencimiento']);
        final diasRestantes = fechaVenc.difference(DateTime.now()).inDays;

        return PreAprobado(
          id: p['id'],
          montoMaximo: (p['monto_maximo'] as num).toDouble(),
          plazoSugeridoMeses: p['plazo_sugerido_meses'],
          teaReferencial: (p['tea_referencial'] as num).toDouble(),
          scoreConfianza: p['score_confianza'],
          fechaVencimiento: p['fecha_vencimiento'],
          diasRestantes: diasRestantes,
        );
      }).toList();

      isLoadingPreaprobados = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar preaprobados: $e';
      isLoadingPreaprobados = false;
      notifyListeners();
    }
  }

  Future<void> preEvaluar() async {
    if (documento.isEmpty || nombres.isEmpty || ingresosEstimados <= 0) {
      errorMensaje = 'Completa todos los campos obligatorios';
      notifyListeners();
      return;
    }

    isLoadingEvaluacion = true;
    errorMensaje = null;
    resultadoCalificacion = null;
    notifyListeners();

    // Simulación de pre-evaluación local
    await Future.delayed(const Duration(seconds: 2));

    // Lógica simple de evaluación
    if (ingresosEstimados <= 0) {
      resultadoCalificacion = 'NO_PROCEDE';
      motivoResultado = 'Ingresos insuficientes';
    } else if (montoSolicitado > ingresosEstimados * 10) {
      resultadoCalificacion = 'REVISAR';
      motivoResultado = 'Monto solicitado alto respecto a ingresos';
    } else if (documento.length != 8) {
      resultadoCalificacion = 'REVISAR';
      motivoResultado = 'Documento requiere verificación';
    } else {
      resultadoCalificacion = 'APTO';
      motivoResultado = 'Cliente cumple condiciones básicas';
    }

    isLoadingEvaluacion = false;
    notifyListeners();
  }

  void limpiarFormulario() {
    documento = '';
    nombres = '';
    apellidos = '';
    tipoNegocio = 'Comercio';
    ingresosEstimados = 0;
    montoSolicitado = 5000;
    destinoCredito = '';
    resultadoCalificacion = null;
    motivoResultado = null;
    errorMensaje = null;
    notifyListeners();
  }
}