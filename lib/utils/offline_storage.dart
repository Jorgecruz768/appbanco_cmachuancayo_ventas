import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class SolicitudOffline {
  final String id;
  // Campos del cliente
  final String clienteDni;
  final String clienteNombres;
  final String clienteApellidos;
  final String celular;
  final String email;
  final String direccionNegocio;
  final String prioridadEtiqueta;
  final String direccionVisita;
  final double? latitud;
  final double? longitud;
  final bool? visitaConfirmada;
  // Campos del negocio/crédito
  final String tipoNegocio;
  final String nombreNegocio;
  final int antiguedadMeses;
  final double ingresosEstimados;
  final double gastosMensuales;
  final double patrimonioEstimado;
  final double montoSolicitado;
  final int plazoMeses;
  final String moneda;
  final String tipoCuota;
  final String garantia;
  final String destinoCredito;
  final String firmaBase64;
  // Rutas locales de fotos
  final String? dniAnversoPath;
  final String? dniReversoPath;
  final String? fotoNegocioPath;
  final String? fotoVisitaPath;
  final String? rucPath;
  final String? reciboServiciosPath;
  // Fecha creación
  final String createdAt;

  SolicitudOffline({
    required this.id,
    required this.clienteDni,
    required this.clienteNombres,
    required this.clienteApellidos,
    required this.celular,
    required this.email,
    required this.direccionNegocio,
    this.prioridadEtiqueta = 'normal',
    this.direccionVisita = '',
    this.latitud,
    this.longitud,
    this.visitaConfirmada,
    required this.tipoNegocio,
    required this.nombreNegocio,
    required this.antiguedadMeses,
    required this.ingresosEstimados,
    required this.gastosMensuales,
    required this.patrimonioEstimado,
    required this.montoSolicitado,
    required this.plazoMeses,
    required this.moneda,
    required this.tipoCuota,
    required this.garantia,
    required this.destinoCredito,
    required this.firmaBase64,
    this.dniAnversoPath,
    this.dniReversoPath,
    this.fotoNegocioPath,
    this.fotoVisitaPath,
    this.rucPath,
    this.reciboServiciosPath,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clienteDni': clienteDni,
      'clienteNombres': clienteNombres,
      'clienteApellidos': clienteApellidos,
      'celular': celular,
      'email': email,
      'direccionNegocio': direccionNegocio,
      'prioridadEtiqueta': prioridadEtiqueta,
      'direccionVisita': direccionVisita,
      'latitud': latitud,
      'longitud': longitud,
      'visitaConfirmada': visitaConfirmada,
      'tipoNegocio': tipoNegocio,
      'nombreNegocio': nombreNegocio,
      'antiguedadMeses': antiguedadMeses,
      'ingresosEstimados': ingresosEstimados,
      'gastosMensuales': gastosMensuales,
      'patrimonioEstimado': patrimonioEstimado,
      'montoSolicitado': montoSolicitado,
      'plazoMeses': plazoMeses,
      'moneda': moneda,
      'tipoCuota': tipoCuota,
      'garantia': garantia,
      'destinoCredito': destinoCredito,
      'firmaBase64': firmaBase64,
      'dniAnversoPath': dniAnversoPath,
      'dniReversoPath': dniReversoPath,
      'fotoNegocioPath': fotoNegocioPath,
      'fotoVisitaPath': fotoVisitaPath,
      'rucPath': rucPath,
      'reciboServiciosPath': reciboServiciosPath,
      'createdAt': createdAt,
    };
  }

  factory SolicitudOffline.fromJson(Map<String, dynamic> json) {
    return SolicitudOffline(
      id: json['id'] ?? '',
      clienteDni: json['clienteDni'] ?? '',
      clienteNombres: json['clienteNombres'] ?? '',
      clienteApellidos: json['clienteApellidos'] ?? '',
      celular: json['celular'] ?? '',
      email: json['email'] ?? '',
      direccionNegocio: json['direccionNegocio'] ?? '',
      prioridadEtiqueta: json['prioridadEtiqueta'] ?? 'normal',
      direccionVisita: json['direccionVisita'] ?? '',
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      visitaConfirmada: json['visitaConfirmada'] as bool?,
      tipoNegocio: json['tipoNegocio'] ?? '',
      nombreNegocio: json['nombreNegocio'] ?? '',
      antiguedadMeses: json['antiguedadMeses'] ?? 0,
      ingresosEstimados: (json['ingresosEstimados'] as num?)?.toDouble() ?? 0.0,
      gastosMensuales: (json['gastosMensuales'] as num?)?.toDouble() ?? 0.0,
      patrimonioEstimado: (json['patrimonioEstimado'] as num?)?.toDouble() ?? 0.0,
      montoSolicitado: (json['montoSolicitado'] as num?)?.toDouble() ?? 0.0,
      plazoMeses: json['plazoMeses'] ?? 12,
      moneda: json['moneda'] ?? 'PEN',
      tipoCuota: json['tipoCuota'] ?? 'Fija',
      garantia: json['garantia'] ?? 'Sola Firma',
      destinoCredito: json['destino_credito'] ?? json['destinoCredito'] ?? '',
      firmaBase64: json['firmaBase64'] ?? '',
      dniAnversoPath: json['dniAnversoPath'],
      dniReversoPath: json['dniReversoPath'],
      fotoNegocioPath: json['fotoNegocioPath'],
      fotoVisitaPath: json['fotoVisitaPath'],
      rucPath: json['rucPath'],
      reciboServiciosPath: json['reciboServiciosPath'],
      createdAt: json['createdAt'] ?? '',
    );
  }

  SolicitudOffline copyWith({
    String? dniAnversoPath,
    String? dniReversoPath,
    String? fotoNegocioPath,
    String? fotoVisitaPath,
    String? rucPath,
    String? reciboServiciosPath,
  }) {
    return SolicitudOffline(
      id: id,
      clienteDni: clienteDni,
      clienteNombres: clienteNombres,
      clienteApellidos: clienteApellidos,
      celular: celular,
      email: email,
      direccionNegocio: direccionNegocio,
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
      dniAnversoPath: dniAnversoPath ?? this.dniAnversoPath,
      dniReversoPath: dniReversoPath ?? this.dniReversoPath,
      fotoNegocioPath: fotoNegocioPath ?? this.fotoNegocioPath,
      fotoVisitaPath: fotoVisitaPath ?? this.fotoVisitaPath,
      rucPath: rucPath ?? this.rucPath,
      reciboServiciosPath: reciboServiciosPath ?? this.reciboServiciosPath,
      createdAt: createdAt,
    );
  }
}

class OfflineStorage {
  static const String _keyDrafts = 'offline_solicitudes_drafts';

  // Copia la foto tomada temporalmente a un directorio local persistente
  static Future<String> guardarFotoLocal(String idSolicitud, String tipoDoc, File tempFile) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final offlineFolder = Directory('${docsDir.path}/offline_photos/$idSolicitud');
    if (!await offlineFolder.exists()) {
      await offlineFolder.create(recursive: true);
    }
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = tempFile.path.split('.').last;
    final localPath = '${offlineFolder.path}/${tipoDoc}_$timestamp.$extension';
    
    final localFile = await tempFile.copy(localPath);
    return localFile.path;
  }

  // Guarda o actualiza un borrador offline
  static Future<void> guardarDraft(SolicitudOffline sol) async {
    final prefs = await SharedPreferences.getInstance();
    final draftsList = await cargarDrafts();
    
    // Buscar si ya existe y actualizar, o agregar
    final index = draftsList.indexWhere((item) => item.id == sol.id);
    if (index != -1) {
      draftsList[index] = sol;
    } else {
      draftsList.add(sol);
    }

    final jsonList = draftsList.map((item) => item.toJson()).toList();
    await prefs.setString(_keyDrafts, jsonEncode(jsonList));
  }

  // Carga todos los borradores offline
  static Future<List<SolicitudOffline>> cargarDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_keyDrafts);
    if (rawData == null) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(rawData);
      return jsonList.map((json) => SolicitudOffline.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Elimina un borrador offline y limpia sus fotos locales
  static Future<void> eliminarDraft(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final draftsList = await cargarDrafts();
    draftsList.removeWhere((item) => item.id == id);
    
    final jsonList = draftsList.map((item) => item.toJson()).toList();
    await prefs.setString(_keyDrafts, jsonEncode(jsonList));

    // Intentar borrar la carpeta de fotos locales para liberar espacio
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final offlineFolder = Directory('${docsDir.path}/offline_photos/$id');
      if (await offlineFolder.exists()) {
        await offlineFolder.delete(recursive: true);
      }
    } catch (e) {
      // Ignorar fallos al borrar archivos
    }
  }
}
