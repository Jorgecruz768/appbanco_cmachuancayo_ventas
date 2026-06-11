import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../ui/theme/app_theme.dart';

class DetalleSolicitudScreen extends StatefulWidget {
  final String solicitudId;
  const DetalleSolicitudScreen({super.key, required this.solicitudId});

  @override
  State<DetalleSolicitudScreen> createState() => _DetalleSolicitudScreenState();
}

class _DetalleSolicitudScreenState extends State<DetalleSolicitudScreen> {
  Map<String, dynamic>? solicitud;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    try {
      final supabase = Supabase.instance.client;
      final response = await supabase
          .from('solicitudes_credito')
          .select('''
            *,
            clientes (nombres, apellidos, numero_documento, telefono)
          ''')
          .eq('id', widget.solicitudId)
          .single();
      setState(() {
        solicitud = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Error al cargar detalle: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text('Detalle de Solicitud', style: TextStyle(color: AppTheme.blanco)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

Widget _buildBody() {
  if (isLoading) {
    return const Center(child: CircularProgressIndicator(color: AppTheme.rojo));
  }
  if (error != null) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: AppTheme.rojo, size: 48),
          const SizedBox(height: 16),
          Text(error!, style: const TextStyle(color: AppTheme.blanco)),
        ],
      ),
    );
  }
  if (solicitud == null) return const SizedBox();

  final cliente = solicitud!['clientes'];
  String nombreCliente;
  String dniCliente;
  String telefonoCliente;
  if (cliente == null) {
    nombreCliente = 'Cliente no disponible';
    dniCliente = 'No registrado';
    telefonoCliente = 'No registrado';
  } else {
    nombreCliente = '${cliente['nombres']} ${cliente['apellidos']}';
    dniCliente = cliente['numero_documento'] ?? 'No registrado';
    telefonoCliente = cliente['telefono'] ?? 'No registrado';
  }

  return SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccion('Cliente', [
          'Nombre: $nombreCliente',
          'DNI: $dniCliente',
          'Teléfono: $telefonoCliente',
        ]),
        const SizedBox(height: 16),
        _seccion('Condiciones del crédito', [
          'Monto solicitado: S/. ${solicitud!['monto_solicitado']?.toStringAsFixed(2)}',
          'Plazo: ${solicitud!['plazo_meses']} meses',
          'Cuota estimada: S/. ${solicitud!['cuota_estimada']?.toStringAsFixed(2)}',
          'TEA: ${solicitud!['tea_referencial']}%',
          'Garantía: ${solicitud!['garantia']}',
        ]),
        const SizedBox(height: 16),
        _seccion('Estado actual', [
          'Estado: ${solicitud!['estado']}',
          'Fecha de envío: ${_formatDate(solicitud!['created_at'])}',
          if (solicitud!['updated_at'] != null)
            'Última actualización: ${_formatDate(solicitud!['updated_at'])}',
        ]),
        const SizedBox(height: 16),
        if (solicitud!['numero_expediente'] != null)
          _seccion('Expediente', [
            'Número: ${solicitud!['numero_expediente']}',
            'Tiempo estimado de respuesta: 24-48 horas',
          ]),
      ],
    ),
  );
}

  Widget _seccion(String titulo, List<String> lineas) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(color: AppTheme.rojo, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...lineas.map((l) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(l, style: const TextStyle(color: AppTheme.blanco)),
              )),
        ],
      ),
    );
  }

  String _formatDate(dynamic dateTime) {
    if (dateTime == null) return '';
    final dt = dateTime is DateTime ? dateTime : DateTime.parse(dateTime.toString());
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}