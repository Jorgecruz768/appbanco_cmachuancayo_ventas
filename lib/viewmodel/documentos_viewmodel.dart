import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Documento {
  final String tipo;
  final String label;
  final bool obligatorio;
  File? archivo;
  String? urlSubida;
  bool subiendo = false;
  bool subido = false;
  String? solicitudId;

  Documento({
    required this.tipo,
    required this.label,
    required this.obligatorio,
  });

  String get estado {
    if (subido) return 'LISTO';
    if (archivo != null) return 'POR_SUBIR';
    return obligatorio ? 'OBLIGATORIO' : 'PENDIENTE';
  }

  Color get colorEstado {
    switch (estado) {
      case 'LISTO':
        return Colors.green;
      case 'POR_SUBIR':
        return Colors.blue;
      case 'OBLIGATORIO':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class DocumentosViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  final _picker = ImagePicker();

  String? solicitudId;

  final List<Documento> documentos = [
    Documento(
      tipo: 'dni_anverso',
      label: 'DNI Anverso',
      obligatorio: true,
    ),
    Documento(
      tipo: 'dni_reverso',
      label: 'DNI Reverso',
      obligatorio: true,
    ),
    Documento(
      tipo: 'foto_negocio',
      label: 'Foto del Negocio',
      obligatorio: true,
    ),
    Documento(
      tipo: 'foto_visita',
      label: 'Foto con el Cliente',
      obligatorio: true,
    ),
    Documento(
      tipo: 'ruc',
      label: 'RUC',
      obligatorio: false,
    ),
    Documento(
      tipo: 'recibo_servicios',
      label: 'Recibo de Servicios',
      obligatorio: false,
    ),
  ];

  bool isLoading = false;
  String? errorMensaje;
  bool get todosObligatoriosListos => documentos
      .where((d) => d.obligatorio)
      .every((d) => d.subido);

  Future<void> capturarDocumento(Documento doc, bool desdeCamara) async {
    try {
      final XFile? imagen = await _picker.pickImage(
        source: desdeCamara ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (imagen == null) return;

      doc.archivo = File(imagen.path);
      notifyListeners();

      // Subir automáticamente
      await subirDocumento(doc);
    } catch (e) {
      errorMensaje = 'Error al capturar imagen: $e';
      notifyListeners();
    }
  }

  Future<void> subirDocumento(Documento doc) async {
    if (doc.archivo == null) return;

    doc.subiendo = true;
    errorMensaje = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Sin sesión activa');

      // Nombre del archivo
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = 'documentos/${user.id}/${doc.tipo}_$timestamp.jpg';

      // Subir a Supabase Storage
      await _supabase.storage
          .from('documentos-solicitudes')
          .upload(path, doc.archivo!);

      // Obtener URL pública
      final url = _supabase.storage
          .from('documentos-solicitudes')
          .getPublicUrl(path);

      doc.urlSubida = url;
      doc.subido = true;
      doc.subiendo = false;

      // Guardar en tabla si hay solicitud
      if (solicitudId != null) {
        await _supabase.from('solicitudes_documentos').insert({
          'solicitud_id': solicitudId,
          'tipo_documento': doc.tipo,
          'storage_url': url,
          'tamanio_kb': await doc.archivo!.length() ~/ 1024,
        });
      }

      notifyListeners();
    } catch (e) {
      doc.subiendo = false;
      doc.subido = false;
      errorMensaje = 'Error al subir ${doc.label}: $e';
      notifyListeners();
    }
  }

  void eliminarDocumento(Documento doc) {
    doc.archivo = null;
    doc.urlSubida = null;
    doc.subido = false;
    errorMensaje = null;
    notifyListeners();
  }
}