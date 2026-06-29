import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/offline_storage.dart';

class PasoTransmision {
  final String titulo;
  String descripcion;
  String estado; // pendiente / en_proceso / completado / error

  PasoTransmision({
    required this.titulo,
    required this.descripcion,
    this.estado = 'pendiente',
  });
}

class TransmisionViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  // --- Solicitud a transmitir ---
  String solicitudId = '';
  String clienteNombre = '';

  // --- Pasos visibles (solo hasta recepción del comité) ---
  // Evaluación y Decisión del comité NO se muestran aquí:
  // el comité las gestiona desde la plataforma web admin.
  final List<PasoTransmision> pasos = [
    PasoTransmision(
      titulo: 'Validando datos',
      descripcion: 'Verificando formulario completo',
    ),
    PasoTransmision(
      titulo: 'Validando documentos',
      descripcion: 'Verificando documentos obligatorios',
    ),
    PasoTransmision(
      titulo: 'Registrando en sistema',
      descripcion: 'Guardando en sistema central',
    ),
    PasoTransmision(
      titulo: 'Asignando expediente',
      descripcion: 'Generando número de expediente',
    ),
    PasoTransmision(
      titulo: 'Solicitud enviada',
      descripcion: 'Transmisión completada',
    ),
    PasoTransmision(
      titulo: 'Recepción del comité',
      descripcion: 'En espera en la bandeja del comité',
    ),
  ];

  // --- Estado ---
  bool isTransmitiendo = false;
  bool transmisionCompleta = false;
  bool transmisionFallida = false;
  int pasoActual = -1;
  String? numeroExpediente;
  String? errorMensaje;
  String tiempoEstimado = '24-48 horas';

  // --- Validaciones previas ---
  bool formularioCompleto = false;
  bool documentosCompletos = false;
  bool firmaCliente = false;
  bool buroConsultado = false;
  StreamSubscription? _streamSubscription;

  void inicializar(String idSolicitud, String nombreCliente) {
    solicitudId = idSolicitud;
    clienteNombre = nombreCliente;
  }

  Future<void> verificarRequisitos() async {
    try {
      if (solicitudId.startsWith('offline_')) {
        final drafts = await OfflineStorage.cargarDrafts();
        final draft = drafts.firstWhere(
          (d) => d.id == solicitudId,
          orElse: () => throw Exception('Borrador offline no encontrado'),
        );

        final hasPhotos = draft.dniAnversoPath != null &&
            draft.dniReversoPath != null &&
            draft.fotoNegocioPath != null &&
            draft.fotoVisitaPath != null;

        documentosCompletos = hasPhotos;
        buroConsultado = true; // Buró simulado local
        formularioCompleto = true;
        firmaCliente = draft.firmaBase64.isNotEmpty;
        notifyListeners();
        return;
      }

      final docsResponse = await _supabase
          .from('solicitudes_documentos')
          .select('tipo_documento')
          .eq('solicitud_id', solicitudId);

      final documentosSubidos =
          (docsResponse as List).map((d) => d['tipo_documento']).toList();
      final obligatorios = [
        'dni_anverso',
        'dni_reverso',
        'foto_negocio',
        'foto_visita'
      ];
      documentosCompletos =
          obligatorios.every((doc) => documentosSubidos.contains(doc));

      final buroResponse = await _supabase
          .from('consultas_buro')
          .select('id')
          .eq('solicitud_id', solicitudId)
          .maybeSingle();

      buroConsultado = buroResponse != null;
      formularioCompleto = true;
      firmaCliente = true;

      notifyListeners();
    } catch (e) {
      debugPrint('Error verificando requisitos: $e');
    }
  }

  bool get puedeEnviar =>
      formularioCompleto && documentosCompletos && firmaCliente && buroConsultado;

  List<String> get elementosFaltantes {
    final faltantes = <String>[];
    if (!formularioCompleto) faltantes.add('Formulario de solicitud');
    if (!documentosCompletos) faltantes.add('Documentos obligatorios (4)');
    if (!firmaCliente) faltantes.add('Firma digital del cliente');
    if (!buroConsultado) faltantes.add('Consulta de buró');
    return faltantes;
  }

  Future<void> iniciarTransmision() async {
    if (!puedeEnviar) {
      errorMensaje = 'Completa los elementos faltantes antes de enviar';
      notifyListeners();
      return;
    }

    isTransmitiendo = true;
    transmisionCompleta = false;
    transmisionFallida = false;
    errorMensaje = null;

    for (var paso in pasos) {
      paso.estado = 'pendiente';
      // restaurar descripciones por si se reintenta
    }
    pasos[0].descripcion = 'Verificando formulario completo';
    pasos[1].descripcion = 'Verificando documentos obligatorios';
    pasos[2].descripcion = 'Guardando en sistema central';
    pasos[3].descripcion = 'Generando número de expediente';
    pasos[4].descripcion = 'Transmisión completada';
    pasos[5].descripcion = 'En espera en la bandeja del comité';
    notifyListeners();

    try {
      // ── MODO OFFLINE ──────────────────────────────────────────────────────
      if (solicitudId.startsWith('offline_')) {
        numeroExpediente = 'EXP-OFFLINE-${solicitudId.substring(8, 12)}';

        for (int i = 0; i < pasos.length; i++) {
          pasoActual = i;
          pasos[i].estado = 'en_proceso';
          if (i == 2) pasos[i].descripcion = 'Guardado en cola local';
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 700));
          pasos[i].estado = 'completado';
          notifyListeners();
        }

        isTransmitiendo = false;
        transmisionCompleta = true;
        notifyListeners();
        return;
      }

      // ── MODO ONLINE ───────────────────────────────────────────────────────
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      await _supabase
          .from('asesores_negocio')
          .select('id, agencia_id')
          .eq('user_id', user.id)
          .single();

      // Obtener o generar número de expediente
      final solicitudData = await _supabase
          .from('solicitudes_credito')
          .select('numero_expediente')
          .eq('id', solicitudId)
          .maybeSingle();

      if (solicitudData != null && solicitudData['numero_expediente'] != null) {
        numeroExpediente = solicitudData['numero_expediente'];
      } else {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        numeroExpediente = 'EXP-${timestamp.toString().substring(7)}';
      }

      // ── Pasos 0–4: animación local de transmisión técnica ─────────────────
      for (int i = 0; i < 5; i++) {
        pasoActual = i;
        pasos[i].estado = 'en_proceso';
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 900));

        // En el paso 2 actualizamos la DB a 'recibido_comite'.
        // Si el await tiene éxito (sin excepción), el estado EN LA DB es definitivo.
        if (i == 2) {
          await _supabase.from('solicitudes_credito').update({
            'estado': 'recibido_comite',
            'numero_expediente': numeroExpediente,
            'updated_at': DateTime.now().toIso8601String(),
          }).eq('id', solicitudId);
        }

        pasos[i].estado = 'completado';
        notifyListeners();
      }

      // ── Paso 5: Recepción del comité ──────────────────────────────────────
      // La DB ya tiene 'recibido_comite' desde el paso i==2 (arriba).
      // NO necesitamos esperar el Realtime para saber que llegó — el await
      // de Supabase ya garantizó la escritura. Completamos el paso de inmediato.
      pasoActual = 5;
      pasos[5].estado = 'en_proceso';
      pasos[5].descripcion = 'Confirmando recepción...';
      notifyListeners();

      // Pequeña pausa visual para que el usuario vea el paso 5 animándose
      await Future.delayed(const Duration(milliseconds: 800));

      pasos[5].estado = 'completado';
      pasos[5].descripcion = 'Solicitud en bandeja del comité ✓';
      isTransmitiendo = false;
      transmisionCompleta = true;
      notifyListeners();

    } catch (e) {
      if (pasoActual >= 0 && pasoActual < pasos.length) {
        pasos[pasoActual].estado = 'error';
      }
      transmisionFallida = true;
      isTransmitiendo = false;
      errorMensaje = 'Error en transmisión: $e';
      notifyListeners();
    }
  }

  void reintentar() {
    transmisionFallida = false;
    errorMensaje = null;
    iniciarTransmision();
  }

  void limpiar() {
    _streamSubscription?.cancel();
    isTransmitiendo = false;
    transmisionCompleta = false;
    transmisionFallida = false;
    pasoActual = -1;
    numeroExpediente = null;
    errorMensaje = null;
    formularioCompleto = false;
    documentosCompletos = false;
    firmaCliente = false;
    buroConsultado = false;
    solicitudId = '';
    clienteNombre = '';
    for (var paso in pasos) {
      paso.estado = 'pendiente';
    }
    pasos[0].descripcion = 'Verificando formulario completo';
    pasos[1].descripcion = 'Verificando documentos obligatorios';
    pasos[2].descripcion = 'Guardando en sistema central';
    pasos[3].descripcion = 'Generando número de expediente';
    pasos[4].descripcion = 'Transmisión completada';
    pasos[5].descripcion = 'En espera en la bandeja del comité';
    notifyListeners();
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}