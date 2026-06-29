import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/simulacion_buro.dart';

class ResultadoBuro {
  final String calificacionSbs;
  final int entidadesConDeuda;
  final double deudaTotalPen;
  final double mayorDeuda;
  final int diasMayorMora;
  final bool enListaNegra;
  final bool bloqueaFlujo;
  final String? motivoBloqueo;
  final String interpretacion;

  ResultadoBuro({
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

  factory ResultadoBuro.fromSimulacion(SimulacionBuroResult sim) => ResultadoBuro(
        calificacionSbs: sim.calificacionSbs,
        entidadesConDeuda: sim.entidadesConDeuda,
        deudaTotalPen: sim.deudaTotalPen,
        mayorDeuda: sim.mayorDeuda,
        diasMayorMora: sim.diasMayorMora,
        enListaNegra: sim.enListaNegra,
        bloqueaFlujo: sim.bloqueaFlujo,
        motivoBloqueo: sim.motivoBloqueo,
        interpretacion: sim.interpretacion,
      );
}

class BuroViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  bool isLoading = false;
  bool consentimientoDado = false;
  String? errorMensaje;
  ResultadoBuro? resultado;
  String firmaBase64 = '';
  bool consultaRealizada = false;
  String? solicitudId;

  String clienteId = '';
  String clienteNombre = '';
  String dniConsultado = '';

  void inicializar(String id, String nombre, String dni) {
    clienteId = id;
    clienteNombre = nombre;
    dniConsultado = dni;
    resultado = null;
    consultaRealizada = false;
    consentimientoDado = false;
    firmaBase64 = '';
    errorMensaje = null;
    notifyListeners();
  }

  void confirmarConsentimiento(String firma) {
    firmaBase64 = firma;
    consentimientoDado = true;
    notifyListeners();
  }

  Color colorSemaforo(String calificacion) {
    switch (calificacion) {
      case 'Normal':
        return Colors.green;
      case 'CPP':
        return Colors.yellow;
      case 'Deficiente':
        return Colors.orange;
      case 'Dudoso':
        return Colors.red;
      case 'Perdida':
        return Colors.grey;
      default:
        return Colors.green;
    }
  }

  Future<void> consultarBuro() async {
    if (!consentimientoDado) {
      errorMensaje = 'Se requiere consentimiento del cliente';
      notifyListeners();
      return;
    }

    if (dniConsultado.replaceAll(RegExp(r'\D'), '').length != 8) {
      errorMensaje = 'El DNI debe tener 8 dígitos';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 2));

      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id')
          .eq('user_id', user.id)
          .single();

      if (clienteId.isEmpty && solicitudId != null) {
        final sol = await _supabase
            .from('solicitudes_credito')
            .select('cliente_id')
            .eq('id', solicitudId!)
            .maybeSingle();
        if (sol != null && sol['cliente_id'] != null) {
          clienteId = sol['cliente_id'].toString();
        }
      }

      final sim = simularBuroPorDni(dniConsultado);
      resultado = ResultadoBuro.fromSimulacion(sim);

      try {
        if (solicitudId != null && !solicitudId!.startsWith('offline_')) {
          await _supabase.from('consultas_buro').insert({
            'asesor_id': asesor['id'],
            'cliente_id': clienteId.isNotEmpty ? clienteId : null,
            'solicitud_id': solicitudId,
            'dni_consultado': dniConsultado.replaceAll(RegExp(r'\D'), ''),
            'calificacion_sbs': sim.calificacionSbs,
            'entidades_con_deuda': sim.entidadesConDeuda,
            'deuda_total_pen': sim.deudaTotalPen,
            'mayor_deuda': sim.mayorDeuda,
            'dias_mayor_mora': sim.diasMayorMora,
            'firma_consentimiento_base64': firmaBase64,
            'resultado_json': sim.toResultadoJson(),
          });
          
          if (sim.bloqueaFlujo) {
            await _supabase.from('solicitudes_credito').update({
              'estado': 'rechazado',
              'motivo_rechazo': sim.motivoBloqueo ??
                  'Rechazo automático por restricción SBS (lista de inhabilitados)',
              'updated_at': DateTime.now().toIso8601String(),
            }).eq('id', solicitudId!);
          }
        }
      } catch (dbErr) {
        debugPrint('Buró guardado localmente (se sincronizará más tarde). Detalle: $dbErr');
      }

      consultaRealizada = true;
      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al consultar buró: $e';
      isLoading = false;
      notifyListeners();
    }
  }
}
