import 'package:flutter/material.dart';
import '../../viewmodel/transmision_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class TransmisionScreen extends StatefulWidget {
  final String solicitudId;
  final String clienteNombre;

  const TransmisionScreen({
    super.key,
    required this.solicitudId,
    required this.clienteNombre,
  });

  @override
  State<TransmisionScreen> createState() => _TransmisionScreenState();
}

class _TransmisionScreenState extends State<TransmisionScreen> {
  late TransmisionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TransmisionViewModel();
    _viewModel.inicializar(widget.solicitudId, widget.clienteNombre);
    _viewModel.verificarRequisitos();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Color _colorPaso(String estado) {
    switch (estado) {
      case 'completado':
        return Colors.green;
      case 'en_proceso':
        return AppTheme.rojo;
      case 'error':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _iconoPaso(String estado) {
    switch (estado) {
      case 'completado':
        return Icons.check_circle;
      case 'en_proceso':
        return Icons.radio_button_checked;
      case 'error':
        return Icons.error;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text(
          'Transmisión Electrónica',
          style: TextStyle(
            color: AppTheme.blanco,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: _viewModel.isTransmitiendo
              ? null
              : () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // --- Header ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.rojo,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enviar al Comité',
                    style: TextStyle(
                      color: AppTheme.blanco,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.clienteNombre.isNotEmpty
                        ? 'Cliente: ${widget.clienteNombre}'
                        : 'Transmisión electrónica al sistema central',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── CHECKLIST PREVIA (antes de iniciar) ───────────────────────
            if (!_viewModel.isTransmitiendo &&
                !_viewModel.transmisionCompleta &&
                !_viewModel.transmisionFallida &&
                _viewModel.pasoActual < 0) ...[
              const Text(
                'Verificación previa',
                style: TextStyle(
                  color: AppTheme.blanco,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _itemRequisito(
                'Formulario de solicitud',
                _viewModel.formularioCompleto,
              ),
              _itemRequisito(
                'Documentos obligatorios',
                _viewModel.documentosCompletos,
              ),
              _itemRequisito(
                'Firma digital del cliente',
                _viewModel.firmaCliente,
              ),
              _itemRequisito(
                'Consulta de buró',
                _viewModel.buroConsultado,
              ),
              const SizedBox(height: 16),

              // Elementos faltantes
              if (_viewModel.elementosFaltantes.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Elementos pendientes:',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._viewModel.elementosFaltantes.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.close,
                                  color: Colors.orange, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                e,
                                style: const TextStyle(
                                  color: AppTheme.blanco,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Botón enviar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _viewModel.puedeEnviar
                      ? () => _viewModel.iniciarTransmision()
                      : null,
                  icon: const Icon(Icons.send),
                  label: const Text(
                    'Enviar al Comité',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.rojo,
                    foregroundColor: AppTheme.blanco,
                    disabledBackgroundColor: Colors.grey[700],
                    disabledForegroundColor: Colors.grey[500],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],

            // ── PROGRESO DE TRANSMISIÓN ────────────────────────────────────
            if (_viewModel.isTransmitiendo ||
                _viewModel.transmisionCompleta ||
                _viewModel.transmisionFallida ||
                _viewModel.pasoActual >= 0) ...[
              const Text(
                'Progreso de transmisión',
                style: TextStyle(
                  color: AppTheme.blanco,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _viewModel.pasos.length,
                itemBuilder: (context, index) {
                  final paso = _viewModel.pasos[index];
                  final esUltimo = index == _viewModel.pasos.length - 1;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Línea vertical + ícono
                      Column(
                        children: [
                          Icon(
                            _iconoPaso(paso.estado),
                            color: _colorPaso(paso.estado),
                            size: 28,
                          ),
                          if (!esUltimo)
                            Container(
                              width: 2,
                              height: 40,
                              color: paso.estado == 'completado'
                                  ? Colors.green
                                  : Colors.grey[700],
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    paso.titulo,
                                    style: TextStyle(
                                      color: paso.estado == 'pendiente'
                                          ? AppTheme.grisTexto
                                          : AppTheme.blanco,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (paso.estado == 'en_proceso') ...[
                                    const SizedBox(width: 8),
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        color: AppTheme.rojo,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                paso.descripcion,
                                style: const TextStyle(
                                  color: AppTheme.grisTexto,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              // ── Error de transmisión ─────────────────────────────────────
              if (_viewModel.transmisionFallida) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _viewModel.errorMensaje ?? 'Error desconocido',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _viewModel.reintentar,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.rojo,
                            foregroundColor: AppTheme.blanco,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],



              // ── Éxito: expediente recibido por el comité ─────────────────
              if (_viewModel.transmisionCompleta) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.green,
                        size: 60,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '¡Expediente enviado al comité!',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Número de expediente:',
                        style: TextStyle(color: AppTheme.grisTexto),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _viewModel.numeroExpediente ?? '',
                        style: const TextStyle(
                          color: AppTheme.rojo,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Nota informativa
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.grisOscuro,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline,
                                color: AppTheme.grisTexto, size: 18),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'La solicitud está en manos del comité.\n'
                                'Solo ellos pueden aprobar o rechazar.\n'
                                'Puedes ver el estado actualizado desde '
                                '"Mis Solicitudes" en la app del cliente o '
                                'en la plataforma web.',
                                style: TextStyle(
                                  color: AppTheme.grisTexto,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tiempo estimado de respuesta: ${_viewModel.tiempoEstimado}',
                        style: const TextStyle(
                          color: AppTheme.grisTexto,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            _viewModel.limpiar();
                            Navigator.pushReplacementNamed(context, '/cartera');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.rojo,
                            foregroundColor: AppTheme.blanco,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Volver a la Cartera'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemRequisito(String label, bool completo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: completo
              ? Colors.green.withValues(alpha: 0.5)
              : Colors.grey[700]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            completo ? Icons.check_circle : Icons.radio_button_unchecked,
            color: completo ? Colors.green : Colors.grey,
            size: 22,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: completo ? AppTheme.blanco : AppTheme.grisTexto,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
