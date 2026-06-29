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
                      // --- Oferta Preaprobada ---
                      if (_viewModel.ofertaPreaprobada != null) ...[
                        _seccion(
                          titulo: '🔥 Oferta Preaprobada Disponible',
                          hijo: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.rojo.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.rojo, width: 1.5),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Monto Máximo',
                                              style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'S/. ${(_viewModel.ofertaPreaprobada!['monto_maximo'] as num).toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                color: AppTheme.rojo,
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            const Text(
                                              'Plazo Sugerido',
                                              style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${_viewModel.ofertaPreaprobada!['plazo_sugerido_meses']} meses',
                                              style: const TextStyle(
                                                color: AppTheme.blanco,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const Divider(color: AppTheme.grisTexto, height: 20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'TEA Referencial: ${_viewModel.ofertaPreaprobada!['tea_referencial']}%',
                                          style: const TextStyle(color: AppTheme.blanco, fontSize: 13),
                                        ),
                                        Text(
                                          'Confianza: ${_viewModel.ofertaPreaprobada!['score_confianza']}%',
                                          style: const TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/solicitud',
                                      arguments: {
                                        'preaprobado': true,
                                        'clienteId': widget.clienteId,
                                        'nombres': _viewModel.nombre,
                                        'apellidos': _viewModel.apellidos,
                                        'documento': _viewModel.documento,
                                        'telefono': _viewModel.telefono,
                                        'direccion': _viewModel.direccion,
                                        'monto': (_viewModel.ofertaPreaprobada!['monto_maximo'] as num).toDouble(),
                                        'plazo': _viewModel.ofertaPreaprobada!['plazo_sugerido_meses'],
                                        'tea': (_viewModel.ofertaPreaprobada!['tea_referencial'] as num).toDouble(),
                                        'tipoNegocio': _viewModel.tipoNegocio,
                                        'nombreNegocio': _viewModel.nombreNegocio,
                                        'ingresos': _viewModel.ingresosEstimados,
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.arrow_forward),
                                  label: const Text('Iniciar Solicitud Preaprobada'),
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
                      ],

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
                      // --- Comportamiento de Pagos ---
                      if (_viewModel.creditos.isNotEmpty) ...[
                        _seccion(
                          titulo: 'Comportamiento de Pagos (Historial)',
                          hijo: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Días de atraso por crédito registrado',
                                style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 120,
                                child: CustomPaint(
                                  painter: HistorialPagosPainter(_viewModel.creditos),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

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

class HistorialPagosPainter extends CustomPainter {
  final List<CreditoHistorial> creditos;
  HistorialPagosPainter(this.creditos);

  @override
  void paint(Canvas canvas, Size size) {
    if (creditos.isEmpty) return;

    final paintLine = Paint()
      ..color = AppTheme.grisTexto.withOpacity(0.3)
      ..strokeWidth = 2.0;

    final paintDot = Paint()..style = PaintingStyle.fill;
    final paintText = TextPainter(textDirection: TextDirection.ltr);

    double stepX = size.width / (creditos.length + 1);
    
    // Dibujar línea horizontal base
    canvas.drawLine(Offset(0, size.height - 30), Offset(size.width, size.height - 30), paintLine);

    for (int i = 0; i < creditos.length; i++) {
      final c = creditos[i];
      double x = stepX * (i + 1);
      
      double maxMoraRepresentable = 60.0;
      double yVal = (c.diasMora.toDouble() / maxMoraRepresentable) * (size.height - 60);
      if (yVal > size.height - 60) yVal = size.height - 60;
      double y = (size.height - 30) - yVal;

      Color color = Colors.green;
      if (c.diasMora > 0 && c.diasMora <= 15) {
        color = Colors.orange;
      } else if (c.diasMora > 15) {
        color = Colors.red;
      }

      final paintBar = Paint()
        ..color = color.withOpacity(0.4)
        ..style = PaintingStyle.fill;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 12, y, x + 12, size.height - 30),
          const Radius.circular(4),
        ),
        paintBar,
      );

      paintDot.color = color;
      canvas.drawCircle(Offset(x, y), 6, paintDot);

      final textSpan = TextSpan(
        text: c.producto.split(' ').first,
        style: const TextStyle(color: Colors.white70, fontSize: 10),
      );
      paintText.text = textSpan;
      paintText.layout();
      paintText.paint(canvas, Offset(x - paintText.width / 2, size.height - 22));

      final scoreSpan = TextSpan(
        text: c.diasMora > 0 ? '${c.diasMora}d' : 'OK',
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      );
      paintText.text = scoreSpan;
      paintText.layout();
      paintText.paint(canvas, Offset(x - paintText.width / 2, y - 18));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}