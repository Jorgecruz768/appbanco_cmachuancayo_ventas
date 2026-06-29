import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SolicitudAdminDetalle {
  final String id;
  final String numeroExpediente;
  final String clienteNombre;
  final String clienteDni;
  final String calificacionSbs;
  final String tipoNegocio;
  final String nombreNegocio;
  final double ingresosEstimados;
  final double gastosMensuales;
  final double montoSolicitado;
  final int plazoMeses;
  final double cuotaEstimada;
  final double teaReferencial;
  final String destinoCredito;
  final String estado;
  final String? firmaDigitalUrl;
  final String? asesorNombre;
  final DateTime createdAt;
  final DateTime updatedAt;
  List<Map<String, dynamic>> documentos;
  Map<String, dynamic>? buro;

  // Campos adicionales del comité
  final double? montoAprobado;
  final double? cuotaDefinitiva;
  final String? motivoRechazo;
  final int? diaPago;
  final DateTime? fechaDesembolso;
  final String? comentarioComite;

  SolicitudAdminDetalle({
    required this.id,
    required this.numeroExpediente,
    required this.clienteNombre,
    required this.clienteDni,
    required this.calificacionSbs,
    required this.tipoNegocio,
    required this.nombreNegocio,
    required this.ingresosEstimados,
    required this.gastosMensuales,
    required this.montoSolicitado,
    required this.plazoMeses,
    required this.cuotaEstimada,
    required this.teaReferencial,
    required this.destinoCredito,
    required this.estado,
    this.firmaDigitalUrl,
    this.asesorNombre,
    required this.createdAt,
    required this.updatedAt,
    this.documentos = const [],
    this.buro,
    this.montoAprobado,
    this.cuotaDefinitiva,
    this.motivoRechazo,
    this.diaPago,
    this.fechaDesembolso,
    this.comentarioComite,
  });
}

class AdminWebViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<SolicitudAdminDetalle> solicitudes = [];
  bool isLoading = false;
  String? errorMensaje;
  String queryBuscador = '';
  String filtroEstado = 'todos'; // todos, recibido_comite, en_evaluacion, aprobado, rechazado, desembolsado

  // Métricas
  int get totalSolicitudes => solicitudes.length;
  int get totalAprobadas => solicitudes.where((s) => s.estado == 'aprobado' || s.estado == 'desembolsado').length;
  int get totalRechazadas => solicitudes.where((s) => s.estado == 'rechazado').length;
  int get totalPendientes => solicitudes.where((s) => s.estado == 'recibido_comite' || s.estado == 'en_evaluacion' || s.estado == 'solicitada_cliente' || s.estado == 'enviado').length;
  double get montoAcumuladoAprobado => solicitudes
      .where((s) => s.estado == 'aprobado' || s.estado == 'desembolsado')
      .fold(0.0, (sum, s) => sum + (s.montoAprobado ?? s.montoSolicitado));

  Future<void> cargarSolicitudes() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('solicitudes_credito')
          .select('''
            id,
            numero_expediente,
            tipo_negocio,
            nombre_negocio,
            ingresos_estimados,
            gastos_mensuales,
            monto_solicitado,
            plazo_meses,
            cuota_estimada,
            tea_referencial,
            destino_credito,
            estado,
            firma_digital_url,
            created_at,
            updated_at,
            cliente_id,
            monto_aprobado,
            cuota_definitiva,
            motivo_rechazo,
            dia_pago,
            fecha_desembolso,
            comentario_comite,
             clientes ( nombres, apellidos, numero_documento, calificacion_sbs ),
             asesor_id,
             asesores_negocio ( nombres, apellidos )
           ''')
          .inFilter('estado', ['recibido_comite', 'en_evaluacion', 'aprobado', 'rechazado', 'desembolsado'])
          .order('created_at', ascending: false);

      final list = response as List;
      solicitudes = [];

      for (var s in list) {
        final cliente = s['clientes'];
        final asesor = s['asesores_negocio'];

        final nombreCliente = cliente != null ? '${cliente['nombres']} ${cliente['apellidos']}' : 'Cliente no disponible';
        final dniCliente = cliente != null ? cliente['numero_documento'] as String : '';
        final califSbs = cliente != null ? cliente['calificacion_sbs'] as String : 'Normal';
        final nombreAsesor = asesor != null ? '${asesor['nombres']} ${asesor['apellidos']}' : 'Sin Asignar';

        // Cargar documentos relacionados
        final docsResponse = await _supabase
            .from('solicitudes_documentos')
            .select('id, tipo_documento, storage_url, tamanio_kb')
            .eq('solicitud_id', s['id']);

        // Cargar buró si existe
        final buroResponse = await _supabase
            .from('consultas_buro')
            .select('calificacion_sbs, deuda_total_pen, mayor_deuda, dias_mayor_mora, resultado_json')
            .eq('solicitud_id', s['id'])
            .maybeSingle();

        final fechaDesStr = s['fecha_desembolso'] as String?;

        solicitudes.add(SolicitudAdminDetalle(
          id: s['id'],
          numeroExpediente: s['numero_expediente'] ?? 'Sin expediente',
          clienteNombre: nombreCliente,
          clienteDni: dniCliente,
          calificacionSbs: califSbs,
          tipoNegocio: s['tipo_negocio'] ?? '',
          nombreNegocio: s['nombre_negocio'] ?? '',
          ingresosEstimados: (s['ingresos_estimados'] as num?)?.toDouble() ?? 0.0,
          gastosMensuales: (s['gastos_mensuales'] as num?)?.toDouble() ?? 0.0,
          montoSolicitado: (s['monto_solicitado'] as num?)?.toDouble() ?? 0.0,
          plazoMeses: s['plazo_meses'] ?? 0,
          cuotaEstimada: (s['cuota_estimada'] as num?)?.toDouble() ?? 0.0,
          teaReferencial: (s['tea_referencial'] as num?)?.toDouble() ?? 0.0,
          destinoCredito: s['destino_credito'] ?? '',
          estado: s['estado'] ?? 'borrador',
          firmaDigitalUrl: s['firma_digital_url'],
          asesorNombre: nombreAsesor,
          createdAt: DateTime.parse(s['created_at']),
          updatedAt: DateTime.parse(s['updated_at']),
          documentos: (docsResponse as List).map((d) => d as Map<String, dynamic>).toList(),
          buro: buroResponse,
          montoAprobado: (s['monto_aprobado'] as num?)?.toDouble(),
          cuotaDefinitiva: (s['cuota_definitiva'] as num?)?.toDouble(),
          motivoRechazo: s['motivo_rechazo'] as String?,
          diaPago: s['dia_pago'] as int?,
          fechaDesembolso: fechaDesStr != null ? DateTime.tryParse(fechaDesStr) : null,
          comentarioComite: s['comentario_comite'] as String?,
        ));
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar solicitudes: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  List<SolicitudAdminDetalle> get solicitudesFiltradas {
    return solicitudes.where((s) {
      // Filtro por buscador
      final matchQuery = s.clienteNombre.toLowerCase().contains(queryBuscador.toLowerCase()) ||
          s.clienteDni.contains(queryBuscador) ||
          s.numeroExpediente.toLowerCase().contains(queryBuscador.toLowerCase());

      // Filtro por estado
      final matchEstado = filtroEstado == 'todos' || s.estado == filtroEstado || (filtroEstado == 'solicitada_cliente' && s.estado == 'enviado');

      return matchQuery && matchEstado;
    }).toList();
  }

  Future<bool> cambiarEstado(String solicitudId, String nuevoEstado) async {
    try {
      await _supabase
          .from('solicitudes_credito')
          .update({
            'estado': nuevoEstado,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', solicitudId);

      await cargarSolicitudes();
      return true;
    } catch (e) {
      errorMensaje = 'Error al cambiar estado: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> aprobarSolicitud({
    required String solicitudId,
    required double montoAprobado,
    required String comentarioComite,
    required int diaPago,
    required DateTime fechaDesembolso,
    required double cuotaDefinitiva,
  }) async {
    try {
      await _supabase
          .from('solicitudes_credito')
          .update({
            'estado': 'aprobado',
            'monto_aprobado': montoAprobado,
            'comentario_comite': comentarioComite,
            'dia_pago': diaPago,
            'fecha_desembolso': fechaDesembolso.toIso8601String().substring(0, 10),
            'cuota_definitiva': cuotaDefinitiva,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', solicitudId);

      await cargarSolicitudes();
      return true;
    } catch (e) {
      errorMensaje = 'Error al aprobar solicitud: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> rechazarSolicitud({
    required String solicitudId,
    required String motivoRechazo,
  }) async {
    try {
      await _supabase
          .from('solicitudes_credito')
          .update({
            'estado': 'rechazado',
            'motivo_rechazo': motivoRechazo,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', solicitudId);

      await cargarSolicitudes();
      return true;
    } catch (e) {
      errorMensaje = 'Error al rechazar solicitud: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> desembolsarSolicitud(SolicitudAdminDetalle s) async {
    try {
      final fechaDesembolsoStr = s.fechaDesembolso?.toIso8601String().substring(0, 10) ??
          DateTime.now().toIso8601String().substring(0, 10);

      // 1. Actualizar estado de la solicitud en Supabase a 'desembolsado'
      // Esto dispara el trigger 'trigger_crear_credito_desde_solicitud' que crea
      // automáticamente el registro en 'creditos', las cuotas y la notificación.
      await _supabase
          .from('solicitudes_credito')
          .update({
            'estado': 'desembolsado',
            'fecha_desembolso': fechaDesembolsoStr,
          })
          .eq('id', s.id);

      await cargarSolicitudes();
      return true;
    } catch (e) {
      errorMensaje = 'Error al desembolsar crédito: $e';
      notifyListeners();
      return false;
    }
  }

  void setFiltro(String filtro) {
    filtroEstado = filtro;
    notifyListeners();
  }

  void setQuery(String query) {
    queryBuscador = query;
    notifyListeners();
  }
}
