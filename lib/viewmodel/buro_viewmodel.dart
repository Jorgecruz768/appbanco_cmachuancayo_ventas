import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResultadoBuro {
  final String calificacionSbs;
  final int entidadesConDeuda;
  final double deudaTotalPen;
  final double mayorDeuda;
  final int diasMayorMora;
  final bool enListaNegra;
  final String? motivoBloqueo;
  final String interpretacion;

  ResultadoBuro({
    required this.calificacionSbs,
    required this.entidadesConDeuda,
    required this.deudaTotalPen,
    required this.mayorDeuda,
    required this.diasMayorMora,
    required this.enListaNegra,
    this.motivoBloqueo,
    required this.interpretacion,
  });
}

class BuroViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // --- Estado ---
  bool isLoading = false;
  bool consentimientoDado = false;
  String? errorMensaje;
  ResultadoBuro? resultado;
  String firmaBase64 = '';
  bool consultaRealizada = false;
  String? solicitudId;  // ← AGREGAR

  // --- Cliente actual ---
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

  // Simulación de Edge Function de buró
  Future<void> consultarBuro() async {
    print('💾 Insertando buró con solicitudId: $solicitudId');
    if (!consentimientoDado) {
      errorMensaje = 'Se requiere consentimiento del cliente';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      // Simular respuesta del buró según DNI
      await Future.delayed(const Duration(seconds: 2));

      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id')
          .eq('user_id', user.id)
          .single();

      // Simulación de resultado según último dígito del DNI
      final ultimoDigito = int.tryParse(
            dniConsultado.isNotEmpty
                ? dniConsultado[dniConsultado.length - 1]
                : '0',
          ) ??
          0;

      String calificacion;
      int entidades;
      double deudaTotal;
      double mayorDeuda;
      int diasMora;
      bool enListaNegra = false;
      String? motivoBloqueo;

      if (ultimoDigito <= 6) {
        calificacion = 'Normal';
        entidades = ultimoDigito % 3;
        deudaTotal = ultimoDigito * 1500.0;
        mayorDeuda = ultimoDigito * 800.0;
        diasMora = 0;
      } else if (ultimoDigito == 7) {
        calificacion = 'CPP';
        entidades = 2;
        deudaTotal = 12000.0;
        mayorDeuda = 8000.0;
        diasMora = 15;
      } else if (ultimoDigito == 8) {
        calificacion = 'Deficiente';
        entidades = 3;
        deudaTotal = 25000.0;
        mayorDeuda = 15000.0;
        diasMora = 45;
      } else {
        calificacion = 'Normal';
        entidades = 1;
        deudaTotal = 5000.0;
        mayorDeuda = 5000.0;
        diasMora = 0;
        enListaNegra = true;
        motivoBloqueo = 'Cliente registrado en lista de inhabilitados SBS';
      }

      // Generar interpretación automática
      String interpretacion;
      if (enListaNegra) {
        interpretacion =
            'ALERTA: Cliente en lista de restricción. No procede evaluación.';
      } else if (diasMora == 0 && entidades <= 1) {
        interpretacion =
            'Cliente con historial limpio en $entidades entidad(es). '
            'Deuda total S/. ${deudaTotal.toStringAsFixed(0)}. '
            'Sin mora histórica. Recomendación: proceder con la evaluación.';
      } else if (diasMora > 0 && diasMora <= 30) {
        interpretacion =
            'Cliente con $entidades entidades activas y $diasMora días de mora. '
            'Deuda total S/. ${deudaTotal.toStringAsFixed(0)}. '
            'Recomendación: evaluar con cautela.';
      } else {
        interpretacion =
            'Cliente con historial negativo. $diasMora días de mora máxima. '
            'Deuda total S/. ${deudaTotal.toStringAsFixed(0)}. '
            'Recomendación: requiere comité especial.';
      }

      resultado = ResultadoBuro(
        calificacionSbs: calificacion,
        entidadesConDeuda: entidades,
        deudaTotalPen: deudaTotal,
        mayorDeuda: mayorDeuda,
        diasMayorMora: diasMora,
        enListaNegra: enListaNegra,
        motivoBloqueo: motivoBloqueo,
        interpretacion: interpretacion,
      );

      // Guardar en Supabase
      await _supabase.from('consultas_buro').insert({
        'asesor_id': asesor['id'],
        'cliente_id': clienteId.isNotEmpty ? clienteId : null,
        'solicitud_id': solicitudId,
         // ← AGREGAR
        'dni_consultado': dniConsultado,
        'calificacion_sbs': calificacion,
        'entidades_con_deuda': entidades,
        'deuda_total_pen': deudaTotal,
        'mayor_deuda': mayorDeuda,
        'dias_mayor_mora': diasMora,
        'firma_consentimiento_base64': firmaBase64,
        'resultado_json': {
          'calificacion': calificacion,
          'entidades': entidades,
          'deuda_total': deudaTotal,
          'en_lista_negra': enListaNegra,
        },
      });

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