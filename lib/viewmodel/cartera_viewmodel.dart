import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/simulacion_buro.dart';
import '../utils/offline_storage.dart';

class ClienteCartera {
  final String id;
  final String nombre;
  final String tipoGestion;
  final String estado;
  final String dni;
  final String distrito;
  final double monto;
  final String prioridad;
  final int scorePrioridad;

  ClienteCartera({
    required this.id,
    required this.nombre,
    required this.tipoGestion,
    required this.estado,
    required this.dni,
    required this.distrito,
    required this.monto,
    required this.prioridad,
    required this.scorePrioridad,
  });
}

class CarteraViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  String nombreOficial = '';
  String codigoOficial = '';
  final String fechaHoy =
      '${DateTime.now().day.toString().padLeft(2, '0')}/'
      '${DateTime.now().month.toString().padLeft(2, '0')}/'
      '${DateTime.now().year}';

  List<ClienteCartera> clientes = [];
  List<SolicitudOffline> offlineDrafts = [];
  String filtroActual = 'Todos';
  bool isLoading = false;
  String? errorMensaje;
  String busquedaTexto = '';

  int get totalVisitas => clientes.length;
  int get visitados => clientes.where((c) => c.estado == 'visitado').length;
  int get pendientes => clientes.where((c) => c.estado == 'pendiente').length;

  Future<void> cargarOfflineDrafts() async {
    offlineDrafts = await OfflineStorage.cargarDrafts();
    notifyListeners();
  }

  Future<void> cargarDatos() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();
    await cargarOfflineDrafts();

    try {
      // Obtener usuario autenticado
      final user = _supabase.auth.currentUser;
      if (user == null) {
        errorMensaje = 'No hay sesión activa';
        isLoading = false;
        notifyListeners();
        return;
      }

      // Obtener datos del asesor
      final asesorResponse = await _supabase
          .from('asesores_negocio')
          .select()
          .eq('user_id', user.id)
          .single();

      nombreOficial =
          '${asesorResponse['nombres']} ${asesorResponse['apellidos']}';
      codigoOficial = asesorResponse['codigo_empleado'];

      // Obtener cartera del día
      final hoy = DateTime.now().toIso8601String().substring(0, 10);
      final carteraResponse = await _supabase
          .from('cartera_diaria')
          .select('''
            id,
            tipo_gestion,
            prioridad,
            score_prioridad,
            estado_visita,
            clientes (
              id,
              nombres,
              apellidos,
              numero_documento,
              direccion,
              ingresos_estimados
            )
          ''')
          .eq('asesor_id', asesorResponse['id'])
          .eq('fecha_asignacion', hoy)
          .order('score_prioridad', ascending: false);

      clientes = (carteraResponse as List).map((item) {
        final cliente = item['clientes'];
        final direccion = (cliente['direccion'] as String?) ?? '';
        final partes = direccion.split(',');
        final distrito = partes.length > 1 ? partes.last.trim() : direccion;

        return ClienteCartera(
          id: cliente['id'],
          nombre: '${cliente['nombres']} ${cliente['apellidos']}',
          tipoGestion: item['tipo_gestion'],
          estado: item['estado_visita'],
          dni: cliente['numero_documento'],
          distrito: distrito,
          monto: (cliente['ingresos_estimados'] as num?)?.toDouble() ?? 0.0,
          prioridad: item['prioridad'],
          scorePrioridad: item['score_prioridad'] ?? 0,
        );
      }).toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar la cartera: $e';
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> logout() async {
  await _supabase.auth.signOut();
  notifyListeners();
  }
  void setFiltro(String filtro) {
  filtroActual = filtro;
  notifyListeners();
  }
  void setBusqueda(String texto) {
  busquedaTexto = texto;
  notifyListeners();
  }

  List<ClienteCartera> get clientesFiltrados {
  List<ClienteCartera> resultado = [];
  
  // Aplicar filtro por tipo
  if (filtroActual == 'Todos') {
    resultado = clientes;
  } else if (filtroActual == 'Renovaciones') {
    resultado = clientes.where((c) => c.tipoGestion == 'RENOVACION').toList();
  } else if (filtroActual == 'Nuevas') {
    resultado = clientes.where((c) => c.tipoGestion == 'NUEVA_SOLICITUD').toList();
  } else if (filtroActual == 'En mora') {
    resultado = clientes.where((c) => c.tipoGestion == 'RECUPERACION_MORA').toList();
  } else if (filtroActual == 'Visitados') {
    resultado = clientes.where((c) => c.estado == 'visitado').toList();
  } else {
    resultado = clientes;
  }
  
  // Aplicar búsqueda por nombre o DNI
  if (busquedaTexto.isNotEmpty) {
    resultado = resultado.where((c) {
      final nombreCompleto = c.nombre.toLowerCase();
      final dniSearch = c.dni;
      final busqueda = busquedaTexto.toLowerCase();
      return nombreCompleto.contains(busqueda) || dniSearch.contains(busqueda);
    }).toList();
  }
  
  return resultado;
  }

  Future<bool> sincronizarSolicitudOffline(SolicitudOffline draft) async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id, agencia_id')
          .eq('user_id', user.id)
          .single();

      // 1. Crear o buscar cliente
      String clienteId;
      final clienteExistente = await _supabase
          .from('clientes')
          .select('id')
          .eq('numero_documento', draft.clienteDni)
          .maybeSingle();

      if (clienteExistente != null) {
        clienteId = clienteExistente['id'];
        await _supabase.from('clientes').update({
          'nombres': draft.clienteNombres,
          'apellidos': draft.clienteApellidos,
          'telefono': draft.celular,
          'email': draft.email,
          'direccion': draft.direccionNegocio,
          'tipo_negocio': draft.tipoNegocio,
          'nombre_negocio': draft.nombreNegocio,
          'antiguedad_negocio_meses': draft.antiguedadMeses,
          'ingresos_estimados': draft.ingresosEstimados,
        }).eq('id', clienteId);
      } else {
        final nuevoCliente = await _supabase.from('clientes').insert({
          'numero_documento': draft.clienteDni,
          'tipo_documento': 'DNI',
          'nombres': draft.clienteNombres,
          'apellidos': draft.clienteApellidos,
          'telefono': draft.celular,
          'email': draft.email,
          'direccion': draft.direccionNegocio,
          'tipo_negocio': draft.tipoNegocio,
          'nombre_negocio': draft.nombreNegocio,
          'antiguedad_negocio_meses': draft.antiguedadMeses,
          'ingresos_estimados': draft.ingresosEstimados,
          'calificacion_sbs': 'Normal',
        }).select();
        clienteId = nuevoCliente[0]['id'];
      }

      // 2. Crear solicitud de crédito en Supabase
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final expNum = 'EXP-${timestamp.toString().substring(7)}';

      final solResponse = await _supabase.from('solicitudes_credito').insert({
        'numero_expediente': expNum,
        'asesor_id': asesor['id'],
        'agencia_id': asesor['agencia_id'],
        'cliente_id': clienteId,
        'tipo_negocio': draft.tipoNegocio,
        'nombre_negocio': draft.nombreNegocio,
        'antiguedad_negocio_meses': draft.antiguedadMeses,
        'ingresos_estimados': draft.ingresosEstimados,
        'gastos_mensuales': draft.gastosMensuales,
        'patrimonio_estimado': draft.patrimonioEstimado,
        'monto_solicitado': draft.montoSolicitado,
        'plazo_meses': draft.plazoMeses,
        'moneda': draft.moneda,
        'tipo_cuota': draft.tipoCuota,
        'garantia': draft.garantia,
        'destino_credito': draft.destinoCredito,
        'cuota_estimada': (draft.montoSolicitado * 1.05) / draft.plazoMeses,
        'tea_referencial': 42.0,
        'estado': 'borrador',
        'firma_digital_url': draft.firmaBase64,
      }).select();

      final solicitudId = solResponse[0]['id'];

      // 3. Subir fotos guardadas localmente a Supabase Storage
      final Map<String, String?> localPhotos = {
        'dni_anverso': draft.dniAnversoPath,
        'dni_reverso': draft.dniReversoPath,
        'foto_negocio': draft.fotoNegocioPath,
        'foto_visita': draft.fotoVisitaPath,
        'ruc': draft.rucPath,
        'recibo_servicios': draft.reciboServiciosPath,
      };

      for (var entry in localPhotos.entries) {
        final tipoDoc = entry.key;
        final localPath = entry.value;
        if (localPath != null && localPath.isNotEmpty) {
          final file = File(localPath);
          if (await file.exists()) {
            final fileTimestamp = DateTime.now().millisecondsSinceEpoch;
            final path = '$solicitudId/${tipoDoc}_$fileTimestamp.jpg';

            // Subir archivo a storage
            await _supabase.storage
                .from('documentos-solicitudes')
                .upload(path, file);

            final publicUrl = _supabase.storage
                .from('documentos-solicitudes')
                .getPublicUrl(path);

            // Insertar metadata
            await _supabase.from('solicitudes_documentos').insert({
              'solicitud_id': solicitudId,
              'tipo_documento': tipoDoc,
              'storage_url': publicUrl,
              'tamanio_kb': await file.length() ~/ 1024,
            });
          }
        }
      }

      // 4. Buró simulado determinista según último dígito del DNI
      final simBuro = simularBuroPorDni(draft.clienteDni);

      await _supabase.from('consultas_buro').insert({
        'asesor_id': asesor['id'],
        'cliente_id': clienteId,
        'solicitud_id': solicitudId,
        'dni_consultado': draft.clienteDni.replaceAll(RegExp(r'\D'), ''),
        'calificacion_sbs': simBuro.calificacionSbs,
        'entidades_con_deuda': simBuro.entidadesConDeuda,
        'deuda_total_pen': simBuro.deudaTotalPen,
        'mayor_deuda': simBuro.mayorDeuda,
        'dias_mayor_mora': simBuro.diasMayorMora,
        'resultado_json': simBuro.toResultadoJson(),
      });

      await _supabase.from('clientes').update({
        'calificacion_sbs': simBuro.calificacionSbs,
      }).eq('id', clienteId);

      if (simBuro.bloqueaFlujo) {
        await _supabase.from('solicitudes_credito').update({
          'estado': 'rechazado',
          'motivo_rechazo': simBuro.motivoBloqueo ??
              'Rechazo automático por restricción SBS (lista de inhabilitados)',
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', solicitudId);

        await OfflineStorage.eliminarDraft(draft.id);
        errorMensaje =
            simBuro.motivoBloqueo ?? 'Cliente en lista de inhabilitados. Solicitud rechazada.';
        isLoading = false;
        notifyListeners();
        return false;
      }

      // 5. Enviar oficialmente a Comité
      await _supabase.from('solicitudes_credito').update({
        'estado': 'recibido_comite',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', solicitudId);

      // 6. Limpiar borrador local
      await OfflineStorage.eliminarDraft(draft.id);

      await cargarDatos();
      return true;
    } catch (e) {
      errorMensaje = 'Error al sincronizar: $e';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}