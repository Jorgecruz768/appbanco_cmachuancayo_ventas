import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../viewmodel/ficha_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class FichaClienteScreen extends StatefulWidget {
  final String clienteId;
  final String nombreCliente;

  const FichaClienteScreen({
    super.key,
    required this.clienteId,
    required this.nombreCliente,
  });

  @override
  State<FichaClienteScreen> createState() => _FichaClienteScreenState();
}

class _FichaClienteScreenState extends State<FichaClienteScreen> {
  final FichaViewModel _viewModel = FichaViewModel();

  @override
  void initState() {
    print('===== FICHA DEBUG =====');
    print('ID recibido: "${widget.clienteId}"');
    print('Longitud: ${widget.clienteId.length}');
    print('=======================');
    super.initState();
    _viewModel.cargarFicha(widget.clienteId);
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Color _colorCredito(String estado) {
    switch (estado) {
      case 'vigente':
        return Colors.green;
      case 'vencido':
        return Colors.red;
      case 'pagado':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Future<void> _llamarCliente(String telefono) async {
    final uri = Uri.parse('tel:$telefono');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: Text(
          widget.nombreCliente.split(' ').first,
          style: const TextStyle(
            color: AppTheme.blanco,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: _viewModel.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.rojo),
            )
          : _viewModel.errorMensaje != null
              ? Center(
                  child: Text(
                    _viewModel.errorMensaje!,
                    style: const TextStyle(color: AppTheme.blanco),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // --- Encabezado cliente ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.grisMedio,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: AppTheme.rojo,
                              child: Text(
                                _viewModel.nombre.isNotEmpty
                                    ? _viewModel.nombre[0]
                                    : '?',
                                style: const TextStyle(
                                  color: AppTheme.blanco,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_viewModel.nombre} ${_viewModel.apellidos}',
                                    style: const TextStyle(
                                      color: AppTheme.blanco,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'DNI: ${_viewModel.documento}',
                                    style: const TextStyle(
                                      color: AppTheme.grisTexto,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Semáforo SBS
                                  Row(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: _viewModel.colorSemaforo,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'SBS: ${_viewModel.calificacionSbs}',
                                        style: TextStyle(
                                          color: _viewModel.colorSemaforo,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- Datos de contacto ---
                      _seccion(
                        titulo: 'Contacto y Negocio',
                        hijo: Column(
                          children: [
                            _filaInfo(Icons.phone, 'Teléfono',
                                _viewModel.telefono),
                            const SizedBox(height: 8),
                            _filaInfo(Icons.location_on, 'Dirección',
                                _viewModel.direccion),
                            const SizedBox(height: 8),
                            _filaInfo(Icons.store, 'Negocio',
                                _viewModel.nombreNegocio),
                            const SizedBox(height: 8),
                            _filaInfo(Icons.category, 'Tipo',
                                _viewModel.tipoNegocio),
                            const SizedBox(height: 8),
                            _filaInfo(
                              Icons.attach_money,
                              'Ingresos estimados',
                              'S/. ${_viewModel.ingresosEstimados.toStringAsFixed(2)}',
                            ),
                            const SizedBox(height: 12),
                            // Botón llamar
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    _llamarCliente(_viewModel.telefono),
                                icon: const Icon(Icons.call),
                                label: const Text('Llamar al cliente'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: AppTheme.blanco,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- Posición del cliente ---
                      _seccion(
                        titulo: 'Posición en el Sistema',
                        hijo: Row(
                          children: [
                            Expanded(
                              child: _miniTarjeta(
                                'Deuda total',
                                'S/. ${_viewModel.deudaTotal.toStringAsFixed(0)}',
                                AppTheme.rojo,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _miniTarjeta(
                                'Vigentes',
                                '${_viewModel.creditosVigentes}',
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _miniTarjeta(
                                'En mora',
                                '${_viewModel.creditosEnMora}',
                                Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- Historial crediticio ---
                      _seccion(
                        titulo: 'Historial Crediticio',
                        hijo: Column(
                          children: _viewModel.creditos.isEmpty
                              ? [
                                  const Text(
                                    'Sin historial crediticio',
                                    style:
                                        TextStyle(color: AppTheme.grisTexto),
                                  )
                                ]
                              : _viewModel.creditos.map((credito) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppTheme.grisOscuro,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: _colorCredito(credito.estado)
                                            .withValues(alpha: 0.4), // ← CORREGIDO
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              credito.producto,
                                              style: const TextStyle(
                                                color: AppTheme.blanco,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _colorCredito(
                                                        credito.estado)
                                                    .withValues(alpha: 0.2), // ← CORREGIDO
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                credito.estado.toUpperCase(),
                                                style: TextStyle(
                                                  color: _colorCredito(
                                                      credito.estado),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'S/. ${credito.monto.toStringAsFixed(2)} · ${credito.plazoMeses} meses · TEA ${credito.tea}%',
                                          style: const TextStyle(
                                            color: AppTheme.grisTexto,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        // Barra de pagos
                                        Row(
                                          children: [
                                            Expanded(
                                              child: LinearProgressIndicator(
                                                value: credito.cuotasTotal > 0
                                                    ? credito.cuotasPagadas /
                                                        credito.cuotasTotal
                                                    : 0,
                                                backgroundColor:
                                                    Colors.grey[800],
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  _colorCredito(credito.estado),
                                                ),
                                                minHeight: 6,
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${credito.cuotasPagadas}/${credito.cuotasTotal}',
                                              style: const TextStyle(
                                                color: AppTheme.grisTexto,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (credito.diasMora > 0) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            '⚠ ${credito.diasMora} días de mora',
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _seccion({required String titulo, required Widget hijo}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: AppTheme.blanco,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          hijo,
        ],
      ),
    );
  }

  Widget _filaInfo(IconData icono, String label, String valor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, color: AppTheme.rojo, size: 18),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            color: AppTheme.grisTexto,
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(
              color: AppTheme.blanco,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _miniTarjeta(String label, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.grisOscuro,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.grisTexto,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}