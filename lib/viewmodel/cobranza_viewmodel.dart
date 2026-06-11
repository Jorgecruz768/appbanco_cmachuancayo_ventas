import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ClienteMora {
  final String creditoId;
  final String clienteId;
  final String nombreCompleto;
  final String telefono;
  final int diasMora;
  final double saldoVencido;
  final double montoTotal;

  ClienteMora({
    required this.creditoId,
    required this.clienteId,
    required this.nombreCompleto,
    required this.telefono,
    required this.diasMora,
    required this.saldoVencido,
    required this.montoTotal,
  });
}

class CobranzaViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<ClienteMora> moraClientes = [];
  bool isLoading = false;
  String? errorMensaje;

  // Getters
  double get totalVencido => moraClientes.fold(0, (sum, c) => sum + c.saldoVencido);
  int get totalClientesMora => moraClientes.length;

  // Colores por días de mora
  Color colorPorDiasMora(int dias) {
    if (dias <= 30) return Colors.yellow.shade700;      // Amarillo
    if (dias <= 60) return Colors.orange;               // Naranja
    return Colors.red;                                   // Rojo
  }

  // Cargar clientes en mora (créditos con dias_mora > 0)
  Future<void> cargarMora() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      // Obtener el asesor autenticado
      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id')
          .eq('user_id', user.id)
          .single();

      // Consultar créditos en mora del asesor (unir con clientes)
      final response = await _supabase
          .from('creditos')
          .select('''
            id,
            dias_mora,
            saldo_actual,
            monto_desembolsado,
            cliente_id,
            clientes (
              nombres,
              apellidos,
              telefono
            )
          ''')
          .eq('asesor_id', asesor['id'])
          .gt('dias_mora', 0)
          .order('dias_mora', ascending: false);

      moraClientes = (response as List).map((c) {
        final cliente = c['clientes'];
        final nombre = '${cliente['nombres']} ${cliente['apellidos']}';
        final telefono = cliente['telefono'] ?? 'Sin teléfono';
        final saldoVencido = (c['saldo_actual'] as num?)?.toDouble() ?? 0.0;
        final montoTotal = (c['monto_desembolsado'] as num?)?.toDouble() ?? 0.0;

        return ClienteMora(
          creditoId: c['id'],
          clienteId: c['cliente_id'],
          nombreCompleto: nombre,
          telefono: telefono,
          diasMora: c['dias_mora'] ?? 0,
          saldoVencido: saldoVencido,
          montoTotal: montoTotal,
        );
      }).toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar cartera vencida: $e';
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> registrarAccion({
    required String clienteId,
    required String creditoId,
    required String tipoGestion,
    required String resultado,
    double? montoPagado,
    DateTime? fechaCompromiso,
    double? montoCompromiso,
    String? observaciones,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id')
          .eq('user_id', user.id)
          .single();

      // Insertar la acción de cobranza
      await _supabase.from('acciones_cobranza').insert({
        'asesor_id': asesor['id'],
        'cliente_id': clienteId,
        'credito_id': creditoId,
        'tipo_gestion': tipoGestion,
        'resultado': resultado,
        'monto_pagado': montoPagado,
        'fecha_compromiso': fechaCompromiso?.toIso8601String().split('T').first,
        'monto_compromiso': montoCompromiso,
        'observaciones': observaciones,
        'timestamp_gestion': DateTime.now().toIso8601String(),
      });

      // ✅ ACTUALIZACIÓN DEL SALDO Y DÍAS DE MORA (solo si es pago parcial)
      if (resultado == 'pago_parcial' && montoPagado != null && montoPagado > 0) {
        // 1. Obtener el crédito actual
        final creditoActual = await _supabase
            .from('creditos')
            .select('saldo_actual, dias_mora')
            .eq('id', creditoId)
            .single();

        double saldoAnterior = (creditoActual['saldo_actual'] as num).toDouble();
        int diasMoraActual = creditoActual['dias_mora'] ?? 0;
        double nuevoSaldo = saldoAnterior - montoPagado;

        // 2. Si el nuevo saldo es <= 0, significa que pagó todo -> días de mora = 0
        int nuevosDiasMora = (nuevoSaldo <= 0) ? 0 : diasMoraActual;

        // 3. Actualizar el crédito
        await _supabase
            .from('creditos')
            .update({
              'saldo_actual': nuevoSaldo < 0 ? 0 : nuevoSaldo,
              'dias_mora': nuevosDiasMora,
            })
            .eq('id', creditoId);
      }

      // Si hay compromiso de pago, programar notificación local (opcional)
      if (resultado == 'compromiso_pago' && fechaCompromiso != null) {
        // Aquí iría la lógica de notificación (próximo paso)
      }

      errorMensaje = null;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al registrar acción: $e';
      notifyListeners();
    }
  }
}