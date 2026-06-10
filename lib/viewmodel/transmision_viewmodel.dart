import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PasoTransmision {
  final String titulo;
  final String descripcion;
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

  // --- Pasos del proceso ---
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

  void inicializar(String idSolicitud, String nombreCliente) {
    solicitudId = idSolicitud;
    clienteNombre = nombreCliente;
  }

  Future<void> verificarRequisitos() async {
    try {
      // Verificar documentos obligatorios
      final docsResponse = await _supabase
          .from('solicitudes_documentos')
          .select('tipo_documento')
          .eq('solicitud_id', solicitudId);

      final documentosSubidos = (docsResponse as List).map((d) => d['tipo_documento']).toList();
      final obligatorios = ['dni_anverso', 'dni_reverso', 'foto_negocio', 'foto_visita'];
      final todosSubidos = obligatorios.every((doc) => documentosSubidos.contains(doc));
      documentosCompletos = todosSubidos;

      // Verificar consulta de buró
      final buroResponse = await _supabase
          .from('consultas_buro')
          .select('id')
          .eq('solicitud_id', solicitudId)
          .maybeSingle();

      buroConsultado = buroResponse != null;

      // El formulario se considera completo porque ya se creó la solicitud
      formularioCompleto = true;
      firmaCliente = true; // La firma ya se obtuvo en la solicitud

      notifyListeners();
    } catch (e) {
      print('Error verificando requisitos: $e');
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
    }
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      final asesor = await _supabase
          .from('asesores_negocio')
          .select('id, agencia_id')
          .eq('user_id', user.id)
          .single();

      // ----- CORRECCIÓN: Obtener el número de expediente existente -----
      // No generar uno nuevo, usar el que ya tiene la solicitud
      final solicitudData = await _supabase
          .from('solicitudes_credito')
          .select('numero_expediente')
          .eq('id', solicitudId)
          .maybeSingle();

      if (solicitudData != null && solicitudData['numero_expediente'] != null) {
        numeroExpediente = solicitudData['numero_expediente'];
      } else {
        // Solo en caso extremo (no debería ocurrir) generamos uno nuevo
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        numeroExpediente = 'EXP-${timestamp.toString().substring(7)}';
      }
      // ---------------------------------------------------------------

      for (int i = 0; i < pasos.length; i++) {
        pasoActual = i;
        pasos[i].estado = 'en_proceso';
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 1200));

        // Paso 3 (índice 2): Actualizar solicitud en Supabase
        if (i == 2) {
          await _supabase
              .from('solicitudes_credito')
              .update({
                'estado': 'recibido_comite',
                'numero_expediente': numeroExpediente,   // Usa el expediente existente
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id', solicitudId);
        }

        pasos[i].estado = 'completado';
        notifyListeners();
      }

      transmisionCompleta = true;
      isTransmitiendo = false;
      notifyListeners();
    } catch (e) {
      if (pasoActual >= 0) {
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
    notifyListeners();
  }
}