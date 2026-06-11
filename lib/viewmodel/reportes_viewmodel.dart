import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductividadAsesor {
  final String asesorNombre;
  final int enviadas;
  final int aprobadas;
  final int desembolsadas;
  final double montoTotal;
  final double tasaAprobacion;

  ProductividadAsesor({
    required this.asesorNombre,
    required this.enviadas,
    required this.aprobadas,
    required this.desembolsadas,
    required this.montoTotal,
    required this.tasaAprobacion,
  });
}

class ReportesViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<ProductividadAsesor> productividad = [];
  bool isLoading = false;
  String? errorMensaje;
  String perfil = 'operador';

  Future<void> cargarReporteMensual() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesorInfo = await _supabase
          .from('asesores_negocio')
          .select('id, perfil, agencia_id')
          .eq('user_id', user.id)
          .single();

      perfil = asesorInfo['perfil'] ?? 'operador';

      final now = DateTime.now();
      final primerDia = DateTime(now.year, now.month, 1).toIso8601String().split('T')[0];
      final ultimoDia = DateTime(now.year, now.month + 1, 0).toIso8601String().split('T')[0];

      if (perfil == 'operador') {
        final response = await _supabase
            .from('solicitudes_credito')
            .select('estado, monto_solicitado')
            .eq('asesor_id', asesorInfo['id'])
            .gte('created_at', primerDia)
            .lte('created_at', ultimoDia);

        final enviadas = response.length;
        final aprobadas = response.where((s) => s['estado'] == 'aprobado').length;
        final desembolsadas = response.where((s) => s['estado'] == 'desembolsado').length;
        
        double montoTotal = 0.0;
        for (var s in response) {
          montoTotal += (s['monto_solicitado'] as num?)?.toDouble() ?? 0.0;
        }
        
        final double tasa = (aprobadas / (enviadas > 0 ? enviadas : 1)) * 100;

        productividad = [
          ProductividadAsesor(
            asesorNombre: 'Tú',
            enviadas: enviadas,
            aprobadas: aprobadas,
            desembolsadas: desembolsadas,
            montoTotal: montoTotal,
            tasaAprobacion: tasa,
          ),
        ];
      } else {
        final asesores = await _supabase
            .from('asesores_negocio')
            .select('id, nombres, apellidos')
            .eq('agencia_id', asesorInfo['agencia_id']);

        List<ProductividadAsesor> lista = [];
        for (var a in asesores) {
          final solicitudes = await _supabase
              .from('solicitudes_credito')
              .select('estado, monto_solicitado')
              .eq('asesor_id', a['id'])
              .gte('created_at', primerDia)
              .lte('created_at', ultimoDia);

          final enviadas = solicitudes.length;
          final aprobadas = solicitudes.where((s) => s['estado'] == 'aprobado').length;
          final desembolsadas = solicitudes.where((s) => s['estado'] == 'desembolsado').length;
          
          double montoTotal = 0.0;
          for (var s in solicitudes) {
            montoTotal += (s['monto_solicitado'] as num?)?.toDouble() ?? 0.0;
          }
          
          final double tasa = (aprobadas / (enviadas > 0 ? enviadas : 1)) * 100;

          lista.add(ProductividadAsesor(
            asesorNombre: '${a['nombres']} ${a['apellidos']}',
            enviadas: enviadas,
            aprobadas: aprobadas,
            desembolsadas: desembolsadas,
            montoTotal: montoTotal,
            tasaAprobacion: tasa,
          ));
        }
        productividad = lista;
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar reporte: $e';
      isLoading = false;
      notifyListeners();
    }
  }
}