import 'package:flutter/material.dart';
import '../../viewmodel/cobranza_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class CobranzaScreen extends StatefulWidget {
  const CobranzaScreen({super.key});

  @override
  State<CobranzaScreen> createState() => _CobranzaScreenState();
}

class _CobranzaScreenState extends State<CobranzaScreen> {
  final CobranzaViewModel _viewModel = CobranzaViewModel();

  String? _tipoGestionSeleccionado;
  String? _resultadoSeleccionado;
  bool _mostrarCamposAdicionales = false;
  final _montoPagadoCtrl = TextEditingController();
  final _montoCompromisoCtrl = TextEditingController();
  final _fechaCompromisoCtrl = TextEditingController();
  final _observacionesCtrl = TextEditingController();
  DateTime? _fechaCompromiso;

  @override
  void initState() {
    super.initState();
    _viewModel.cargarMora();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text(
          'Cartera Vencida',
          style: TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.rojo));
    }
    if (_viewModel.errorMensaje != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.rojo, size: 48),
            const SizedBox(height: 16),
            Text(_viewModel.errorMensaje!, style: const TextStyle(color: AppTheme.blanco)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _viewModel.cargarMora(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (_viewModel.moraClientes.isEmpty) {
      return const Center(
        child: Text(
          'No hay clientes en mora',
          style: TextStyle(color: AppTheme.grisTexto, fontSize: 16),
        ),
      );
    }
    return Column(
      children: [
        // Resumen de mora
        Container(
          padding: const EdgeInsets.all(16),
          color: AppTheme.grisMedio,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _indicadorResumen(
                'Clientes',
                '${_viewModel.totalClientesMora}',
                AppTheme.blanco,
              ),
              _indicadorResumen(
                'Deuda vencida',
                'S/. ${_viewModel.totalVencido.toStringAsFixed(2)}',
                AppTheme.rojo,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _viewModel.moraClientes.length,
            itemBuilder: (context, index) {
              final cliente = _viewModel.moraClientes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: AppTheme.grisMedio,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    // Aquí luego mostraremos el formulario de acción
                    _mostrarFormularioAccion(cliente);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Indicador de urgencia (color según días de mora)
                        Container(
                          width: 8,
                          height: 60,
                          decoration: BoxDecoration(
                            color: _viewModel.colorPorDiasMora(cliente.diasMora),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cliente.nombreCompleto,
                                style: const TextStyle(
                                  color: AppTheme.blanco,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${cliente.diasMora} días de mora',
                                style: TextStyle(
                                  color: _viewModel.colorPorDiasMora(cliente.diasMora),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Saldo vencido: S/. ${cliente.saldoVencido.toStringAsFixed(2)}',
                                style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                              ),
                              Text(
                                'Teléfono: ${cliente.telefono}',
                                style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: AppTheme.grisTexto,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _indicadorResumen(String label, String valor, Color color) {
    return Column(
      children: [
        Text(
          valor,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.grisTexto,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _mostrarFormularioAccion(ClienteMora cliente) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.grisMedio,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Registrar acción - ${cliente.nombreCompleto}',
                    style: const TextStyle(color: AppTheme.blanco, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Tipo de gestión
                  const Text('Tipo de gestión *', style: TextStyle(color: AppTheme.grisTexto)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _tipoGestionSeleccionado,
                    dropdownColor: AppTheme.grisMedio,
                    decoration: _inputDecoration(),
                    items: const [
                      DropdownMenuItem(value: 'visita', child: Text('Visita', style: TextStyle(color: AppTheme.blanco))),
                      DropdownMenuItem(value: 'llamada', child: Text('Llamada', style: TextStyle(color: AppTheme.blanco))),
                      DropdownMenuItem(value: 'mensaje', child: Text('Mensaje', style: TextStyle(color: AppTheme.blanco))),
                    ],
                    onChanged: (value) => setModalState(() => _tipoGestionSeleccionado = value),
                  ),
                  const SizedBox(height: 16),

                  // Resultado
                  const Text('Resultado *', style: TextStyle(color: AppTheme.grisTexto)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _resultadoSeleccionado,
                    dropdownColor: AppTheme.grisMedio,
                    decoration: _inputDecoration(),
                    items: const [
                      DropdownMenuItem(value: 'compromiso_pago', child: Text('Compromiso de pago', style: TextStyle(color: AppTheme.blanco))),
                      DropdownMenuItem(value: 'pago_parcial', child: Text('Pago parcial', style: TextStyle(color: AppTheme.blanco))),
                      DropdownMenuItem(value: 'sin_contacto', child: Text('Sin contacto', style: TextStyle(color: AppTheme.blanco))),
                      DropdownMenuItem(value: 'se_niega', child: Text('Se niega a pagar', style: TextStyle(color: AppTheme.blanco))),
                    ],
                    onChanged: (value) {
                      setModalState(() {
                        _resultadoSeleccionado = value;
                        _mostrarCamposAdicionales = value == 'compromiso_pago' || value == 'pago_parcial';
                        if (!_mostrarCamposAdicionales) {
                          _montoPagadoCtrl.clear();
                          _montoCompromisoCtrl.clear();
                          _fechaCompromisoCtrl.clear();
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campos condicionales
                  if (_mostrarCamposAdicionales) ...[
                    if (_resultadoSeleccionado == 'pago_parcial') ...[
                      const Text('Monto pagado (S/.)', style: TextStyle(color: AppTheme.grisTexto)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _montoPagadoCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppTheme.blanco),
                        decoration: _inputDecoration(hint: 'Ej: 500.00'),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_resultadoSeleccionado == 'compromiso_pago') ...[
                      const Text('Monto comprometido (S/.)', style: TextStyle(color: AppTheme.grisTexto)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _montoCompromisoCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppTheme.blanco),
                        decoration: _inputDecoration(hint: 'Ej: 1000.00'),
                      ),
                      const SizedBox(height: 16),
                      const Text('Fecha de compromiso', style: TextStyle(color: AppTheme.grisTexto)),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 90)),
                          );
                          if (date != null) {
                            setModalState(() {
                              _fechaCompromiso = date;
                              _fechaCompromisoCtrl.text = '${date.day}/${date.month}/${date.year}';
                            });
                          }
                        },
                        child: AbsorbPointer(
                          child: TextField(
                            controller: _fechaCompromisoCtrl,
                            style: const TextStyle(color: AppTheme.blanco),
                            decoration: _inputDecoration(hint: 'Seleccionar fecha'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],

                  // Observaciones
                  const Text('Observaciones', style: TextStyle(color: AppTheme.grisTexto)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _observacionesCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: AppTheme.blanco),
                    decoration: _inputDecoration(hint: 'Notas adicionales'),
                  ),
                  const SizedBox(height: 20),

                  // Botones
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.blanco,
                            side: const BorderSide(color: AppTheme.blanco),
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_tipoGestionSeleccionado == null || _resultadoSeleccionado == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Completa los campos obligatorios'), backgroundColor: Colors.red),
                              );
                              return;
                            }
                            // Aquí llamaremos al método guardar del ViewModel
                            await _viewModel.registrarAccion(
                              clienteId: cliente.clienteId,
                              creditoId: cliente.creditoId,
                              tipoGestion: _tipoGestionSeleccionado!,
                              resultado: _resultadoSeleccionado!,
                              montoPagado: double.tryParse(_montoPagadoCtrl.text),
                              fechaCompromiso: _fechaCompromiso,
                              montoCompromiso: double.tryParse(_montoCompromisoCtrl.text),
                              observaciones: _observacionesCtrl.text,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Acción registrada y saldo actualizado'), backgroundColor: Colors.green),
                            );
                            Navigator.pop(context);
                            _viewModel.cargarMora(); // recargar lista
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.rojo),
                          child: const Text('Guardar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration({String hint = ''}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppTheme.grisTexto),
      filled: true,
      fillColor: AppTheme.grisOscuro,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.rojo, width: 2),
      ),
    );
  }
}