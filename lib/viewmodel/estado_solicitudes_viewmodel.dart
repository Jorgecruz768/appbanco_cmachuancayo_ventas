import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SolicitudResumen {
  final String id;
  final String numeroExpediente;
  final String clienteNombre;
  final double montoSolicitado;
  final String estado;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SolicitudResumen({
    required this.id,
    required this.numeroExpediente,
    required this.clienteNombre,
    required this.montoSolicitado,
    required this.estado,
    required this.createdAt,
    this.updatedAt,
  });
}

class EstadoSolicitudesViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<SolicitudResumen> solicitudes = [];
  List<SolicitudResumen> solicitudesClientes = [];
  bool isLoading = false;
  String? errorMensaje;
  String filtroEstado = 'todos'; // 'todos', 'recibido_comite', 'en_evaluacion', 'aprobado', 'rechazado', 'desembolsado'

  final Map<String, String> estadoDisplay = {
    'todos': 'Todas',
    'borrador': 'Borradores',
    'cerrada_sin_visita': 'Cerradas (sin visita)',
    'recibido_comite': 'Recibidas',
    'en_evaluacion': 'En evaluación',
    'aprobado': 'Aprobadas',
    'rechazado': 'Rechazadas',
    'desembolsado': 'Desembolsadas',
  };

  Future<void> cargarSolicitudes() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id')
          .eq('user_id', user.id)
          .single();

      // 1. Cargar solicitudes asignadas a este asesor
      final response = await _supabase
          .from('solicitudes_credito')
          .select('''
            id,
            numero_expediente,
            monto_solicitado,
            estado,
            created_at,
            updated_at,
            cliente_id,
            clientes ( nombres, apellidos )
          ''')
          .eq('asesor_id', asesor['id'])
          .order('created_at', ascending: false);

      solicitudes = (response as List).map((s) {
        final cliente = s['clientes'];
        String nombreCliente;
        if (cliente == null) {
          nombreCliente = 'Cliente no disponible';
        } else {
          nombreCliente = '${cliente['nombres']} ${cliente['apellidos']}';
        }

        return SolicitudResumen(
          id: s['id'],
          numeroExpediente: s['numero_expediente'] ?? 'Sin expediente',
          clienteNombre: nombreCliente,
          montoSolicitado: (s['monto_solicitado'] as num?)?.toDouble() ?? 0.0,
          estado: s['estado'] ?? 'desconocido',
          createdAt: DateTime.parse(s['created_at']),
          updatedAt: s['updated_at'] != null ? DateTime.parse(s['updated_at']) : null,
        );
      }).toList();

      // 2. Cargar solicitudes directas de clientes sin asignar
      final responseClientes = await _supabase
          .from('solicitudes_credito')
          .select('''
            id,
            numero_expediente,
            monto_solicitado,
            estado,
            created_at,
            updated_at,
            cliente_id,
            clientes ( nombres, apellidos )
          ''')
          .inFilter('estado', ['solicitada_cliente', 'enviado'])
          .filter('asesor_id', 'is', null)
          .order('created_at', ascending: false);

      solicitudesClientes = (responseClientes as List).map((s) {
        final cliente = s['clientes'];
        String nombreCliente;
        if (cliente == null) {
          nombreCliente = 'Cliente no disponible';
        } else {
          nombreCliente = '${cliente['nombres']} ${cliente['apellidos']}';
        }

        return SolicitudResumen(
          id: s['id'],
          numeroExpediente: s['numero_expediente'] ?? 'Sin expediente',
          clienteNombre: nombreCliente,
          montoSolicitado: (s['monto_solicitado'] as num?)?.toDouble() ?? 0.0,
          estado: s['estado'] ?? 'desconocido',
          createdAt: DateTime.parse(s['created_at']),
          updatedAt: s['updated_at'] != null ? DateTime.parse(s['updated_at']) : null,
        );
      }).toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar solicitudes: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> atenderSolicitudCliente(String solicitudId) async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id')
          .eq('user_id', user.id)
          .single();

      await _supabase
          .from('solicitudes_credito')
          .update({
            'asesor_id': asesor['id'],
            'estado': 'borrador',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', solicitudId);

      await cargarSolicitudes();
      return true;
    } catch (e) {
      errorMensaje = 'Error al atender la solicitud: $e';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
  List<SolicitudResumen> get solicitudesFiltradas {
    if (filtroEstado == 'todos') return solicitudes;
    return solicitudes.where((s) => s.estado == filtroEstado).toList();
  }

  void setFiltro(String filtro) {
    filtroEstado = filtro;
    notifyListeners();
  }

  Color colorEstado(String estado) {
    switch (estado) {
      case 'borrador':
        return Colors.grey;
      case 'cerrada_sin_visita':
        return Colors.brown;
      case 'recibido_comite':
        return Colors.blue;
      case 'en_evaluacion':
        return Colors.orange;
      case 'aprobado':
        return Colors.green;
      case 'rechazado':
        return Colors.red;
      case 'desembolsado':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}