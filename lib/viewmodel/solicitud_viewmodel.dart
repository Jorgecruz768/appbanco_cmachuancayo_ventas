import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/offline_storage.dart';

class SolicitudViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // --- Control de pasos ---
  int pasoActual = 0;

  String? solicitudId;
  // --- PASO 1: Datos del solicitante ---
  String nombres = '';
  String apellidos = '';
  String documento = '';
  String fechaNacimiento = '';
  String estadoCivil = 'Soltero';
  String gradoInstruccion = 'Secundaria';
  String telefono = '';
  String email = '';

  // --- PASO 2: Datos del negocio ---
  String tipoNegocio = 'Comercio';
  String nombreNegocio = '';
  String direccionNegocio = '';
  int antiguedadMeses = 6;
  double ingresosEstimados = 0;
  double gastosMensuales = 0;
  double patrimonioEstimado = 0;
  String destinoCredito = '';

  // --- Prioridad y ubicación de visita ---
  String prioridadEtiqueta = 'normal';
  String direccionVisita = '';
  double? latitud;
  double? longitud;
  bool? visitaConfirmada;
  double? latitudAsesor;
  double? longitudAsesor;
  bool cargandoUbicacionAsesor = false;

  // --- PASO 3: Condiciones del crédito ---
  double montoSolicitado = 5000;
  int plazoMeses = 12;
  String moneda = 'PEN';
  String tipoCuota = 'mensual';
  String garantia = 'sin_garantia';
  final double tea = 42.0;

  // --- Estado ---
  bool isLoading = false;
  String? errorMensaje;
  String? numeroExpediente;
  bool enviado = false;
  String firmaBase64 = '';

  // --- Bloqueo por comité ---
  // true cuando la solicitud ya fue enviada al comité (no se puede editar)
  bool bloqueadoPorComite = false;
  String estadoActual = 'borrador';

  /// Estados que impiden edición por parte del asesor
  static const List<String> _estadosBloqueados = [
    'recibido_comite', 'en_evaluacion', 'aprobado', 'rechazado', 'desembolsado', 'cerrada_sin_visita'
  ];

  static const List<String> prioridadesDisponibles = ['normal', 'media', 'alta'];

  bool get estaCerradaPorVisita => estadoActual == 'cerrada_sin_visita';

  bool get estaBloqueado => bloqueadoPorComite;
  
  /// Texto descriptivo del estado actual para mostrarlo al asesor
  String get textoEstadoBloqueo {
    switch (estadoActual) {
      case 'recibido_comite': return 'En revisión por el comité';
      case 'en_evaluacion': return 'En evaluación por el comité';
      case 'aprobado': return 'Aprobada por el comité';
      case 'rechazado': return 'Rechazada por el comité';
      case 'desembolsado': return 'Desembolsada';
      case 'cerrada_sin_visita': return 'Cerrada — sin visita';
      default: return 'Enviada';
    }
  }


  // --- Listas opciones ---
  final List<String> estadosCiviles = [
    'Soltero', 'Casado', 'Conviviente', 'Divorciado', 'Viudo'
  ];
  final List<String> gradosInstruccion = [
    'Primaria', 'Secundaria', 'Técnico', 'Universitario'
  ];
  final List<String> tiposNegocio = [
    'Comercio', 'Servicios', 'Producción', 'Agropecuario'
  ];
  final List<int> plazosDisponibles = [3, 6, 12, 18, 24, 36, 48, 60];
  final List<String> tiposCuota = ['mensual', 'quincenal', 'semanal'];
  final List<String> garantias = [
    'sin_garantia', 'aval', 'hipotecaria', 'prendaria'
  ];

  // --- Simulador de cuota (Fórmula francesa CORRECTA) ---
  double get cuotaMensual {
    if (montoSolicitado <= 0 || plazoMeses <= 0) return 0;
    
    // Tasa mensual a partir de TEA
    final tasaMensual = pow(1 + tea / 100, 1 / 12) - 1;
    
    // Fórmula francesa: M = P * (i * (1 + i)^n) / ((1 + i)^n - 1)
    final factor = pow(1 + tasaMensual, plazoMeses);
    final cuota = montoSolicitado * tasaMensual * factor / (factor - 1);
    
    return cuota;
  }

  double get totalPagar => cuotaMensual * plazoMeses;
  double get costoFinanciero => totalPagar - montoSolicitado;

  // --- Validaciones por paso ---
  bool validarPaso1() {
    if (nombres.isEmpty || apellidos.isEmpty) {
      errorMensaje = 'Nombres y apellidos son obligatorios';
      notifyListeners();
      return false;
    }
    if (documento.length != 8) {
      errorMensaje = 'El DNI debe tener 8 dígitos';
      notifyListeners();
      return false;
    }
    if (telefono.length != 9) {
      errorMensaje = 'El teléfono debe tener 9 dígitos';
      notifyListeners();
      return false;
    }
    return true;
  }

  void setPrioridad(String valor) {
    if (prioridadesDisponibles.contains(valor)) {
      prioridadEtiqueta = valor;
      notifyListeners();
    }
  }

  Future<void> obtenerUbicacionAsesor() async {
    cargandoUbicacionAsesor = true;
    notifyListeners();
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        cargandoUbicacionAsesor = false;
        notifyListeners();
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      latitudAsesor = pos.latitude;
      longitudAsesor = pos.longitude;
    } catch (_) {
      // Sin GPS del asesor: la ruta se abrirá solo con destino
    }
    cargandoUbicacionAsesor = false;
    notifyListeners();
  }

  bool validarPasoVisita() {
    if (visitaConfirmada != true) {
      errorMensaje = 'Confirme la reunión con el cliente antes de continuar';
      notifyListeners();
      return false;
    }
    errorMensaje = null;
    return true;
  }

  Future<bool> confirmarVisitaExitosa() async {
    visitaConfirmada = true;
    errorMensaje = null;
    notifyListeners();
    await guardarBorrador();
    return true;
  }

  Future<bool> cerrarPorVisitaFallida({String? motivo}) async {
    if (solicitudId == null || solicitudId!.startsWith('offline_')) {
      errorMensaje = 'Guarde el borrador antes de cerrar la solicitud';
      notifyListeners();
      return false;
    }
    isLoading = true;
    errorMensaje = null;
    notifyListeners();
    try {
      final texto = motivo?.trim().isNotEmpty == true
          ? motivo!.trim()
          : 'Operador no pudo reunirse con el cliente en la visita programada';

      await _supabase.from('solicitudes_credito').update({
        'visita_confirmada': false,
        'visita_confirmada_at': DateTime.now().toIso8601String(),
        'motivo_cierre_visita': texto,
        'estado': 'cerrada_sin_visita',
        'prioridad_etiqueta': prioridadEtiqueta,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', solicitudId!);

      estadoActual = 'cerrada_sin_visita';
      bloqueadoPorComite = true;
      visitaConfirmada = false;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMensaje = 'Error al cerrar solicitud: $e';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Map<String, dynamic> _camposSolicitudPersistencia() {
    final dirVisita = direccionVisita.isNotEmpty ? direccionVisita : direccionNegocio;
    return {
      'tipo_negocio': tipoNegocio,
      'nombre_negocio': nombreNegocio,
      'antiguedad_negocio_meses': antiguedadMeses,
      'ingresos_estimados': ingresosEstimados,
      'gastos_mensuales': gastosMensuales,
      'patrimonio_estimado': patrimonioEstimado,
      'monto_solicitado': montoSolicitado,
      'plazo_meses': plazoMeses,
      'moneda': moneda,
      'tipo_cuota': tipoCuota,
      'garantia': garantia,
      'destino_credito': destinoCredito,
      'cuota_estimada': cuotaMensual,
      'tea_referencial': tea,
      'prioridad_etiqueta': prioridadEtiqueta,
      'direccion_visita': dirVisita,
      'latitud': latitud,
      'longitud': longitud,
      'visita_confirmada': visitaConfirmada,
      if (visitaConfirmada == true)
        'visita_confirmada_at': DateTime.now().toIso8601String(),
      'firma_digital_url': firmaBase64.isNotEmpty ? firmaBase64 : null,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  bool validarPaso2() {
    if (nombreNegocio.isEmpty || direccionNegocio.isEmpty) {
      errorMensaje = 'Nombre y dirección del negocio son obligatorios';
      notifyListeners();
      return false;
    }
    if (ingresosEstimados <= 0) {
      errorMensaje = 'Los ingresos deben ser mayores a cero';
      notifyListeners();
      return false;
    }
    if (antiguedadMeses < 6) {
      errorMensaje = 'El negocio debe tener mínimo 6 meses';
      notifyListeners();
      return false;
    }
    return true;
  }

  void avanzarPaso() {
    bool valido = false;
    switch (pasoActual) {
      case 0:
        valido = validarPaso1();
        break;
      case 1:
        valido = validarPaso2();
        break;
      case 2:
        valido = validarPasoVisita();
        break;
      case 3:
        valido = true;
        break;
      default:
        valido = true;
    }
    if (valido) {
      errorMensaje = null;
      pasoActual++;
      notifyListeners();
    }
  }

  void retrocederPaso() {
    if (pasoActual > 0) {
      pasoActual--;
      errorMensaje = null;
      notifyListeners();
    }
  }

  Future<void> enviarSolicitud() async {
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

      // 1. Crear o buscar el cliente usando los datos del paso 1
      String clienteId;
      final clienteExistente = await _supabase
          .from('clientes')
          .select('id')
          .eq('numero_documento', documento)
          .maybeSingle();

      if (clienteExistente != null) {
        clienteId = clienteExistente['id'];
        await _supabase.from('clientes').update({
          'nombres': nombres,
          'apellidos': apellidos,
          'fecha_nacimiento': fechaNacimiento.isNotEmpty ? fechaNacimiento : null,
          'telefono': telefono,
          'email': email,
          'direccion': direccionNegocio,
          'tipo_negocio': tipoNegocio,
          'nombre_negocio': nombreNegocio,
          'antiguedad_negocio_meses': antiguedadMeses,
          'ingresos_estimados': ingresosEstimados,
        }).eq('id', clienteId);
      } else {
        // Insertar nuevo cliente
        final nuevoCliente = await _supabase.from('clientes').insert({
          'numero_documento': documento,
          'tipo_documento': 'DNI',
          'nombres': nombres,
          'apellidos': apellidos,
          'fecha_nacimiento': fechaNacimiento.isNotEmpty ? fechaNacimiento : null,
          'estado_civil': estadoCivil,
          'telefono': telefono,
          'email': email.isNotEmpty ? email : null,
          'direccion': direccionNegocio,
          'tipo_negocio': tipoNegocio,
          'nombre_negocio': nombreNegocio,
          'antiguedad_negocio_meses': antiguedadMeses,
          'ingresos_estimados': ingresosEstimados,
          'calificacion_sbs': 'Normal',
        }).select();
        clienteId = nuevoCliente[0]['id'];
      }

      // 2. Generar número de expediente
      String expNum;
      if (solicitudId != null) {
        final dbSol = await _supabase
            .from('solicitudes_credito')
            .select('numero_expediente')
            .eq('id', solicitudId!)
            .single();
        expNum = dbSol['numero_expediente'];
      } else {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        expNum = 'EXP-${timestamp.toString().substring(7)}';
      }

      // 3. Insertar o actualizar la solicitud como BORRADOR
      // (el envío al comité ocurre en TransmisionScreen, después de buró + documentos)
      if (solicitudId != null) {
        await _supabase.from('solicitudes_credito').update({
          ..._camposSolicitudPersistencia(),
          'estado': 'borrador',
        }).eq('id', solicitudId!);
      } else {
        final response = await _supabase.from('solicitudes_credito').insert({
          'numero_expediente': expNum,
          'asesor_id': asesor['id'],
          'agencia_id': asesor['agencia_id'],
          'cliente_id': clienteId,
          ..._camposSolicitudPersistencia(),
          'estado': 'borrador',
        }).select();
        solicitudId = response[0]['id'];
      }

      numeroExpediente = expNum;
      enviado = true;
      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al enviar: $e';
      isLoading = false;
      notifyListeners();
    }
  }

  // --- Cargar desde argumentos de Preaprobado / Pre-evaluación ---
  void cargarDesdeArgumentos(Map<String, dynamic> args) {
    if (args.containsKey('preaprobado')) {
      nombres = args['nombres'] ?? '';
      apellidos = args['apellidos'] ?? '';
      documento = args['documento'] ?? '';
      telefono = args['telefono'] ?? '';
      direccionNegocio = args['direccion'] ?? '';
      montoSolicitado = (args['monto'] as num?)?.toDouble() ?? 5000.0;
      plazoMeses = args['plazo'] ?? 12;
      final rawTipo = args['tipoNegocio'] as String?;
      tipoNegocio = (rawTipo != null && tiposNegocio.contains(rawTipo)) ? rawTipo : tiposNegocio.first;
      nombreNegocio = args['nombreNegocio'] ?? '';
      ingresosEstimados = (args['ingresos'] as num?)?.toDouble() ?? 0.0;
    } else if (args.containsKey('preevaluacion')) {
      nombres = args['nombres'] ?? '';
      apellidos = args['apellidos'] ?? '';
      documento = args['documento'] ?? '';
      final rawTipo = args['tipoNegocio'] as String?;
      tipoNegocio = (rawTipo != null && tiposNegocio.contains(rawTipo)) ? rawTipo : tiposNegocio.first;
      ingresosEstimados = (args['ingresos'] as num?)?.toDouble() ?? 0.0;
      montoSolicitado = (args['monto'] as num?)?.toDouble() ?? 5000.0;
      destinoCredito = args['destino'] ?? '';
    }
    notifyListeners();
  }

  // --- Cargar borrador existente ---
  Future<void> cargarBorrador(String id) async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();
    try {
      solicitudId = id;
      final response = await _supabase
          .from('solicitudes_credito')
          .select('''
            *,
            clientes (
              numero_documento,
              nombres,
              apellidos,
              fecha_nacimiento,
              telefono,
              email,
              direccion
            )
          ''')
          .eq('id', id)
          .single();

      final c = response['clientes'];
      if (c != null) {
        nombres = c['nombres'] ?? '';
        apellidos = c['apellidos'] ?? '';
        documento = c['numero_documento'] ?? '';
        fechaNacimiento = c['fecha_nacimiento'] ?? '';
        telefono = c['telefono'] ?? '';
        email = c['email'] ?? '';
        direccionNegocio = c['direccion'] ?? '';
      }

      // --- Bloqueo por estado ---
      estadoActual = response['estado'] ?? 'borrador';
      bloqueadoPorComite = _estadosBloqueados.contains(estadoActual);

      // Sanitize: use DB value only if it exists in the valid options list,
      // otherwise fall back to the first item in the list to avoid DropdownButton assertion errors.
      final rawTipoNegocio = response['tipo_negocio'] as String?;
      tipoNegocio = (rawTipoNegocio != null && tiposNegocio.contains(rawTipoNegocio))
          ? rawTipoNegocio
          : tiposNegocio.first;

      nombreNegocio = response['nombre_negocio'] ?? '';
      antiguedadMeses = response['antiguedad_negocio_meses'] ?? 6;
      ingresosEstimados = (response['ingresos_estimados'] as num?)?.toDouble() ?? 0.0;
      gastosMensuales = (response['gastos_mensuales'] as num?)?.toDouble() ?? 0.0;
      patrimonioEstimado = (response['patrimonio_estimado'] as num?)?.toDouble() ?? 0.0;
      montoSolicitado = (response['monto_solicitado'] as num?)?.toDouble() ?? 5000.0;
      plazoMeses = response['plazo_meses'] ?? 12;

      final rawMoneda = response['moneda'] as String?;
      moneda = (rawMoneda != null && ['PEN', 'USD'].contains(rawMoneda)) ? rawMoneda : 'PEN';

      final rawTipoCuota = response['tipo_cuota'] as String?;
      tipoCuota = (rawTipoCuota != null && tiposCuota.contains(rawTipoCuota))
          ? rawTipoCuota
          : tiposCuota.first;

      final rawGarantia = response['garantia'] as String?;
      garantia = (rawGarantia != null && garantias.contains(rawGarantia))
          ? rawGarantia
          : garantias.first;

      final rawEstadoCivil = (response['clientes']?['estado_civil']) as String?;
      if (rawEstadoCivil != null && estadosCiviles.contains(rawEstadoCivil)) {
        estadoCivil = rawEstadoCivil;
      }

      destinoCredito = response['destino_credito'] ?? '';
      firmaBase64 = response['firma_digital_url'] ?? '';

      prioridadEtiqueta = response['prioridad_etiqueta'] ?? 'normal';
      if (!prioridadesDisponibles.contains(prioridadEtiqueta)) {
        prioridadEtiqueta = 'normal';
      }
      direccionVisita = response['direccion_visita'] ?? c?['direccion'] ?? '';
      latitud = (response['latitud'] as num?)?.toDouble();
      longitud = (response['longitud'] as num?)?.toDouble();
      visitaConfirmada = response['visita_confirmada'] as bool?;

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMensaje = 'Error al cargar borrador: $e';
      notifyListeners();
    }
  }

  // --- Guardar como Borrador ---
  Future<void> guardarBorrador() async {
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
          .eq('numero_documento', documento)
          .maybeSingle();

      if (clienteExistente != null) {
        clienteId = clienteExistente['id'];
        await _supabase.from('clientes').update({
          'nombres': nombres,
          'apellidos': apellidos,
          'telefono': telefono,
          'email': email,
          'direccion': direccionNegocio,
          'tipo_negocio': tipoNegocio,
          'nombre_negocio': nombreNegocio,
          'antiguedad_negocio_meses': antiguedadMeses,
          'ingresos_estimados': ingresosEstimados,
        }).eq('id', clienteId);
      } else {
        final nuevoCliente = await _supabase.from('clientes').insert({
          'numero_documento': documento,
          'tipo_documento': 'DNI',
          'nombres': nombres,
          'apellidos': apellidos,
          'telefono': telefono,
          'email': email,
          'direccion': direccionNegocio,
          'tipo_negocio': tipoNegocio,
          'nombre_negocio': nombreNegocio,
          'antiguedad_negocio_meses': antiguedadMeses,
          'ingresos_estimados': ingresosEstimados,
          'calificacion_sbs': 'Normal',
        }).select();
        clienteId = nuevoCliente[0]['id'];
      }

      // 2. Insertar o actualizar la solicitud como 'borrador'
      if (solicitudId != null && !solicitudId!.startsWith('offline_')) {
        await _supabase.from('solicitudes_credito').update({
          ..._camposSolicitudPersistencia(),
          'estado': 'borrador',
        }).eq('id', solicitudId!);
      } else {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final expNum = 'EXP-DRAFT-${timestamp.toString().substring(7)}';

        final response = await _supabase.from('solicitudes_credito').insert({
          'numero_expediente': expNum,
          'asesor_id': asesor['id'],
          'agencia_id': asesor['agencia_id'],
          'cliente_id': clienteId,
          ..._camposSolicitudPersistencia(),
          'estado': 'borrador',
        }).select();

        solicitudId = response[0]['id'];
        numeroExpediente = expNum;
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      // Intentar guardar como borrador offline si Supabase falla
      try {
        final offlineId = (solicitudId != null && solicitudId!.isNotEmpty) 
            ? solicitudId! 
            : 'offline_${DateTime.now().millisecondsSinceEpoch}';
            
        final sol = SolicitudOffline(
          id: offlineId,
          clienteDni: documento,
          clienteNombres: nombres,
          clienteApellidos: apellidos,
          celular: telefono,
          email: email,
          direccionNegocio: direccionNegocio,
          prioridadEtiqueta: prioridadEtiqueta,
          direccionVisita: direccionVisita,
          latitud: latitud,
          longitud: longitud,
          visitaConfirmada: visitaConfirmada,
          tipoNegocio: tipoNegocio,
          nombreNegocio: nombreNegocio,
          antiguedadMeses: antiguedadMeses,
          ingresosEstimados: ingresosEstimados,
          gastosMensuales: gastosMensuales,
          patrimonioEstimado: patrimonioEstimado,
          montoSolicitado: montoSolicitado,
          plazoMeses: plazoMeses,
          moneda: moneda,
          tipoCuota: tipoCuota,
          garantia: garantia,
          destinoCredito: destinoCredito,
          firmaBase64: firmaBase64,
          createdAt: DateTime.now().toIso8601String(),
        );
        
        await OfflineStorage.guardarDraft(sol);
        solicitudId = offlineId;
        errorMensaje = 'Guardado localmente (sin conexión a internet)';
      } catch (offlineErr) {
        errorMensaje = 'Error al guardar borrador: $e (y error offline: $offlineErr)';
      }
      isLoading = false;
      notifyListeners();
    }
  }

  void cargarDesdeOffline(SolicitudOffline sol) {
    solicitudId = sol.id;
    documento = sol.clienteDni;
    nombres = sol.clienteNombres;
    apellidos = sol.clienteApellidos;
    telefono = sol.celular;
    email = sol.email;
    direccionNegocio = sol.direccionNegocio;
    prioridadEtiqueta = sol.prioridadEtiqueta;
    direccionVisita = sol.direccionVisita;
    latitud = sol.latitud;
    longitud = sol.longitud;
    visitaConfirmada = sol.visitaConfirmada;
    tipoNegocio = sol.tipoNegocio;
    nombreNegocio = sol.nombreNegocio;
    antiguedadMeses = sol.antiguedadMeses;
    ingresosEstimados = sol.ingresosEstimados;
    gastosMensuales = sol.gastosMensuales;
    patrimonioEstimado = sol.patrimonioEstimado;
    montoSolicitado = sol.montoSolicitado;
    plazoMeses = sol.plazoMeses;
    moneda = sol.moneda;
    tipoCuota = sol.tipoCuota;
    garantia = sol.garantia;
    destinoCredito = sol.destinoCredito;
    firmaBase64 = sol.firmaBase64;
    numeroExpediente = 'Offline (${sol.id.length > 12 ? sol.id.substring(8, 12) : sol.id})';
    pasoActual = 0;
    errorMensaje = null;
    notifyListeners();
  }

  void limpiar() {
    pasoActual = 0;
    nombres = '';
    apellidos = '';
    documento = '';
    telefono = '';
    email = '';
    nombreNegocio = '';
    direccionNegocio = '';
    ingresosEstimados = 0;
    gastosMensuales = 0;
    montoSolicitado = 5000;
    plazoMeses = 12;
    destinoCredito = '';
    numeroExpediente = null;
    enviado = false;
    errorMensaje = null;
    firmaBase64 = '';
    solicitudId = null;
    prioridadEtiqueta = 'normal';
    direccionVisita = '';
    latitud = null;
    longitud = null;
    visitaConfirmada = null;
    latitudAsesor = null;
    longitudAsesor = null;
    notifyListeners();
  }
}