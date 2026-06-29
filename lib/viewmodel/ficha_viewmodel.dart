import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreditoHistorial {
  final String producto;
  final double monto;
  final int plazoMeses;
  final double tea;
  final String estado;
  final int cuotasPagadas;
  final int cuotasTotal;
  final int diasMora;
  final String fechaDesembolso;

  CreditoHistorial({
    required this.producto,
    required this.monto,
    required this.plazoMeses,
    required this.tea,
    required this.estado,
    required this.cuotasPagadas,
    required this.cuotasTotal,
    required this.diasMora,
    required this.fechaDesembolso,
  });

  double get porcentajePuntual =>
      cuotasTotal > 0 ? (cuotasPagadas / cuotasTotal) * 100 : 0;
}

class FichaViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // Datos del cliente
  String nombre = '';
  String apellidos = '';
  String documento = '';
  String telefono = '';
  String direccion = '';
  String tipoNegocio = '';
  String nombreNegocio = '';
  String calificacionSbs = '';
  double ingresosEstimados = 0;

  // Créditos
  List<CreditoHistorial> creditos = [];

  // Oferta preaprobada
  Map<String, dynamic>? ofertaPreaprobada;

  bool isLoading = false;
  String? errorMensaje;

  // Getters calculados
  double get deudaTotal => creditos
      .where((c) => c.estado == 'vigente')
      .fold(0, (sum, c) => sum + c.monto);

  int get creditosVigentes =>
      creditos.where((c) => c.estado == 'vigente').length;

  int get creditosEnMora =>
      creditos.where((c) => c.diasMora > 0).length;

  Color get colorSemaforo {
    switch (calificacionSbs) {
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

  Future<void> cargarFicha(String clienteId) async {
    print('🔍 cargarFicha() recibió ID: "$clienteId"');
    
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      // Cargar datos del cliente con maybeSingle()
      final clienteResponse = await _supabase
          .from('clientes')
          .select()
          .eq('id', clienteId)
          .maybeSingle();

      print('📦 Respuesta cliente: $clienteResponse');

      if (clienteResponse == null) {
        print('❌ Cliente NO encontrado con ID: "$clienteId"');
        errorMensaje = 'Cliente no encontrado';
        isLoading = false;
        notifyListeners();
        return;
      }

      print('✅ Cliente encontrado: ${clienteResponse['nombres']}');

      nombre = clienteResponse['nombres'];
      apellidos = clienteResponse['apellidos'];
      documento = clienteResponse['numero_documento'];
      telefono = clienteResponse['telefono'] ?? 'Sin teléfono';
      direccion = clienteResponse['direccion'] ?? 'Sin dirección';
      tipoNegocio = clienteResponse['tipo_negocio'] ?? '';
      nombreNegocio = clienteResponse['nombre_negocio'] ?? '';
      calificacionSbs = clienteResponse['calificacion_sbs'] ?? 'Normal';
      ingresosEstimados =
          (clienteResponse['ingresos_estimados'] as num?)?.toDouble() ?? 0;

      // Cargar créditos
      final creditosResponse = await _supabase
          .from('creditos')
          .select()
          .eq('cliente_id', clienteId)
          .order('created_at', ascending: false);

      print('📊 Créditos encontrados: ${creditosResponse.length}');

      creditos = (creditosResponse as List).map((c) {
        return CreditoHistorial(
          producto: c['producto'] ?? '',
          monto: (c['monto_desembolsado'] as num).toDouble(),
          plazoMeses: c['plazo_meses'],
          tea: (c['tea'] as num).toDouble(),
          estado: c['estado'],
          cuotasPagadas: c['cuotas_pagadas'] ?? 0,
          cuotasTotal: c['cuotas_total'] ?? 0,
          diasMora: c['dias_mora'] ?? 0,
          fechaDesembolso: c['fecha_desembolso'] ?? '',
        );
      }).toList();

      // Cargar oferta preaprobada
      final hoy = DateTime.now().toIso8601String().substring(0, 10);
      try {
        final preResponse = await _supabase
            .from('creditos_preaprobados')
            .select()
            .eq('cliente_id', clienteId)
            .eq('vigente', true)
            .gte('fecha_vencimiento', hoy)
            .maybeSingle();
        ofertaPreaprobada = preResponse;
        print('🎁 Oferta preaprobada cargada: $ofertaPreaprobada');
      } catch (e) {
        print('⚠️ Error al cargar preaprobado: $e');
        ofertaPreaprobada = null;
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ ERROR en cargarFicha: $e');
      errorMensaje = 'Error al cargar la ficha: $e';
      isLoading = false;
      notifyListeners();
    }
  }
}