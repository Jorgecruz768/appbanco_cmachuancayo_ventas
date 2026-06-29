import 'package:flutter/material.dart';
import '../../viewmodel/preevaluacion_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class PreEvaluacionScreen extends StatefulWidget {
  const PreEvaluacionScreen({super.key});

  @override
  State<PreEvaluacionScreen> createState() => _PreEvaluacionScreenState();
}

class _PreEvaluacionScreenState extends State<PreEvaluacionScreen> {
  final PreEvaluacionViewModel _viewModel = PreEvaluacionViewModel();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _docController = TextEditingController();
  final TextEditingController _nombresController = TextEditingController();
  final TextEditingController _apellidosController = TextEditingController();
  final TextEditingController _ingresosController = TextEditingController();
  final TextEditingController _destinoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _docController.dispose();
    _nombresController.dispose();
    _apellidosController.dispose();
    _ingresosController.dispose();
    _destinoController.dispose();
    super.dispose();
  }

  Color _colorResultado(String resultado) {
    switch (resultado) {
      case 'APTO':
        return Colors.green;
      case 'REVISAR':
        return Colors.orange;
      case 'NO_PROCEDE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _textoResultado(String resultado) {
    switch (resultado) {
      case 'APTO':
        return 'Puede continuar la evaluación';
      case 'REVISAR':
        return 'Requiere análisis adicional';
      case 'NO_PROCEDE':
        return 'No cumple condiciones';
      default:
        return '';
    }
  }

  IconData _iconoResultado(String resultado) {
    switch (resultado) {
      case 'APTO':
        return Icons.check_circle;
      case 'REVISAR':
        return Icons.warning;
      case 'NO_PROCEDE':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text(
          'Pre-evaluación',
          style: TextStyle(
            color: AppTheme.blanco,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // --- Título ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.rojo,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nuevo Prospecto',
                      style: TextStyle(
                        color: AppTheme.blanco,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Ingresa los datos básicos para pre-evaluar',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // --- Documento ---
              const Text(
                'Documento de Identidad *',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _docController,
                keyboardType: TextInputType.number,
                maxLength: 8,
                style: const TextStyle(color: AppTheme.blanco),
                decoration: _inputDecoration('DNI (8 dígitos)', Icons.badge),
                onChanged: (v) => _viewModel.documento = v,
                validator: (v) =>
                    v == null || v.length != 8 ? 'Ingresa 8 dígitos' : null,
              ),
              const SizedBox(height: 12),

              // --- Nombres ---
              const Text(
                'Nombres *',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nombresController,
                style: const TextStyle(color: AppTheme.blanco),
                decoration: _inputDecoration('Nombres', Icons.person),
                onChanged: (v) => _viewModel.nombres = v,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 12),

              // --- Apellidos ---
              const Text(
                'Apellidos *',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _apellidosController,
                style: const TextStyle(color: AppTheme.blanco),
                decoration: _inputDecoration('Apellidos', Icons.person_outline),
                onChanged: (v) => _viewModel.apellidos = v,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 12),

              // --- Tipo de negocio ---
              const Text(
                'Tipo de Negocio *',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTheme.grisMedio,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _viewModel.tipoNegocio,
                    dropdownColor: AppTheme.grisMedio,
                    isExpanded: true,
                    items: _viewModel.tiposNegocio.map((tipo) {
                      return DropdownMenuItem(
                        value: tipo,
                        child: Text(
                          tipo,
                          style: const TextStyle(color: AppTheme.blanco),
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() => _viewModel.tipoNegocio = v!);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // --- Ingresos ---
              const Text(
                'Ingresos Estimados Mensuales (S/.) *',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _ingresosController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppTheme.blanco),
                decoration:
                    _inputDecoration('Ej: 3500', Icons.attach_money),
                onChanged: (v) =>
                    _viewModel.ingresosEstimados = double.tryParse(v) ?? 0,
                validator: (v) => v == null || v.isEmpty || double.tryParse(v) == null
                    ? 'Ingresa un monto válido'
                    : null,
              ),
              const SizedBox(height: 12),

              // --- Monto solicitado ---
              const Text(
                'Monto Solicitado (S/.)',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'S/. 500',
                    style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                  ),
                  Expanded(
                    child: Slider(
                      value: _viewModel.montoSolicitado,
                      min: 500,
                      max: 50000,
                      divisions: 99,
                      activeColor: AppTheme.rojo,
                      inactiveColor: AppTheme.grisMedio,
                      onChanged: (v) {
                        setState(() => _viewModel.montoSolicitado = v);
                      },
                    ),
                  ),
                  const Text(
                    'S/. 50K',
                    style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                  ),
                ],
              ),
              Center(
                child: Text(
                  'S/. ${_viewModel.montoSolicitado.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppTheme.rojo,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // --- Destino del crédito ---
              const Text(
                'Destino del Crédito',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _destinoController,
                style: const TextStyle(color: AppTheme.blanco),
                maxLines: 2,
                decoration: _inputDecoration(
                    'Ej: Compra de mercadería', Icons.description),
                onChanged: (v) => _viewModel.destinoCredito = v,
              ),
              const SizedBox(height: 24),

              // --- Botón pre-evaluar ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _viewModel.isLoadingEvaluacion
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            await _viewModel.preEvaluar();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.rojo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _viewModel.isLoadingEvaluacion
                      ? const CircularProgressIndicator(color: AppTheme.blanco)
                      : const Text(
                          'Pre-evaluar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.blanco,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Resultado ---
              if (_viewModel.resultadoCalificacion != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _colorResultado(_viewModel.resultadoCalificacion!)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _colorResultado(
                          _viewModel.resultadoCalificacion!),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _iconoResultado(_viewModel.resultadoCalificacion!),
                        color: _colorResultado(
                            _viewModel.resultadoCalificacion!),
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _viewModel.resultadoCalificacion!,
                        style: TextStyle(
                          color: _colorResultado(
                              _viewModel.resultadoCalificacion!),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _textoResultado(_viewModel.resultadoCalificacion!),
                        style: const TextStyle(
                          color: AppTheme.blanco,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _viewModel.motivoResultado ?? '',
                        style: const TextStyle(
                          color: AppTheme.grisTexto,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_viewModel.resultadoCalificacion == 'APTO') ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/solicitud',
                                arguments: {
                                  'preevaluacion': true,
                                  'nombres': _viewModel.nombres,
                                  'apellidos': _viewModel.apellidos,
                                  'documento': _viewModel.documento,
                                  'tipoNegocio': _viewModel.tipoNegocio,
                                  'ingresos': _viewModel.ingresosEstimados,
                                  'monto': _viewModel.montoSolicitado,
                                  'destino': _viewModel.destinoCredito,
                                },
                              );
                            },
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Iniciar Solicitud Formal'),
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
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icono) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppTheme.grisTexto),
      prefixIcon: Icon(icono, color: AppTheme.rojo),
      filled: true,
      fillColor: AppTheme.grisMedio,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.rojo, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      counterStyle: const TextStyle(color: AppTheme.grisTexto),
    );
  }
}