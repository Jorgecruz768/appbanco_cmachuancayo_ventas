import 'package:flutter/material.dart';
import '../../viewmodel/solicitud_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import 'documentos_screen.dart';
import 'buro_screen.dart';

class SolicitudScreen extends StatefulWidget {
  const SolicitudScreen({super.key});

  @override
  State<SolicitudScreen> createState() => _SolicitudScreenState();
}

class _SolicitudScreenState extends State<SolicitudScreen> {
  final SolicitudViewModel _viewModel = SolicitudViewModel();

  // Controladores paso 1
  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _docCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Controladores paso 2
  final _nombreNegocioCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _ingresosCtrl = TextEditingController();
  final _gastosCtrl = TextEditingController();
  final _patrimonioCtrl = TextEditingController();
  final _destinoCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }
  void _consultarBuro() {
  print('🔍 Enviando a buró con solicitudId: ${_viewModel.solicitudId}');
  Navigator.pushNamed(
    context,
    '/buro',
    arguments: {
      'solicitudId': _viewModel.solicitudId,
    },
  );
}

  @override
  void dispose() {
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _docCtrl.dispose();
    _telefonoCtrl.dispose();
    _emailCtrl.dispose();
    _nombreNegocioCtrl.dispose();
    _direccionCtrl.dispose();
    _ingresosCtrl.dispose();
    _gastosCtrl.dispose();
    _patrimonioCtrl.dispose();
    _destinoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text(
          'Nueva Solicitud',
          style: TextStyle(
            color: AppTheme.blanco,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () {
            if (_viewModel.pasoActual > 0) {
              _viewModel.retrocederPaso();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),

      body: Column(
        children: [
          // --- Indicador de pasos ---
          _indicadorPasos(),

          // --- Contenido del paso ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _contenidoPaso(),
            ),
          ),

          // --- Error ---
          if (_viewModel.errorMensaje != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.red.withOpacity(0.2),
              child: Text(
                _viewModel.errorMensaje!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),

          // --- Botones de navegación ---
          if (!_viewModel.enviado) _botonesNavegacion(),
        ],
      ),
    );
  }

  Widget _indicadorPasos() {
    final pasos = ['Solicitante', 'Negocio', 'Crédito', 'Confirmar'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppTheme.grisMedio,
      child: Row(
        children: List.generate(pasos.length, (index) {
          final activo = index == _viewModel.pasoActual;
          final completado = index < _viewModel.pasoActual;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: completado
                              ? Colors.green
                              : activo
                                  ? AppTheme.rojo
                                  : Colors.grey[700],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: completado
                              ? const Icon(Icons.check,
                                  color: AppTheme.blanco, size: 16)
                              : Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: AppTheme.blanco,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pasos[index],
                        style: TextStyle(
                          color: activo ? AppTheme.rojo : AppTheme.grisTexto,
                          fontSize: 10,
                          fontWeight: activo
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                if (index < pasos.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: completado ? Colors.green : Colors.grey[700],
                      margin: const EdgeInsets.only(bottom: 20),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _contenidoPaso() {
    switch (_viewModel.pasoActual) {
      case 0:
        return _paso1();
      case 1:
        return _paso2();
      case 2:
        return _paso3();
      case 3:
        return _paso4();
      default:
        return _confirmacionEnvio();
    }
  }

  // --- PASO 1: Datos del solicitante ---
  Widget _paso1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulopaso('Datos del Solicitante', Icons.person),
        const SizedBox(height: 16),
        _campo('Nombres *', _nombresCtrl, Icons.person,
            onChanged: (v) => _viewModel.nombres = v),
        _campo('Apellidos *', _apellidosCtrl, Icons.person_outline,
            onChanged: (v) => _viewModel.apellidos = v),
        _campo('DNI *', _docCtrl, Icons.badge,
            keyboardType: TextInputType.number,
            maxLength: 8,
            onChanged: (v) => _viewModel.documento = v),
        _campo('Teléfono *', _telefonoCtrl, Icons.phone,
            keyboardType: TextInputType.number,
            maxLength: 9,
            onChanged: (v) => _viewModel.telefono = v),
        _campo('Correo electrónico', _emailCtrl, Icons.email,
            onChanged: (v) => _viewModel.email = v),
        const SizedBox(height: 12),
        _dropdown('Estado Civil', _viewModel.estadosCiviles,
            _viewModel.estadoCivil, (v) {
          setState(() => _viewModel.estadoCivil = v!);
        }),
        const SizedBox(height: 12),
        _dropdown('Grado de Instrucción', _viewModel.gradosInstruccion,
            _viewModel.gradoInstruccion, (v) {
          setState(() => _viewModel.gradoInstruccion = v!);
        }),
      ],
    );
  }

  // --- PASO 2: Datos del negocio ---
  Widget _paso2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulopaso('Datos del Negocio', Icons.store),
        const SizedBox(height: 16),
        _dropdown('Tipo de Negocio', _viewModel.tiposNegocio,
            _viewModel.tipoNegocio, (v) {
          setState(() => _viewModel.tipoNegocio = v!);
        }),
        const SizedBox(height: 12),
        _campo('Nombre del Negocio *', _nombreNegocioCtrl, Icons.storefront,
            onChanged: (v) => _viewModel.nombreNegocio = v),
        _campo('Dirección del Negocio *', _direccionCtrl, Icons.location_on,
            onChanged: (v) => _viewModel.direccionNegocio = v),
        const SizedBox(height: 12),
        // Antigüedad
        const Text(
          'Antigüedad del Negocio (meses) *',
          style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Text('6',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 12)),
            Expanded(
              child: Slider(
                value: _viewModel.antiguedadMeses.toDouble(),
                min: 6,
                max: 120,
                divisions: 114,
                activeColor: AppTheme.rojo,
                inactiveColor: AppTheme.grisMedio,
                onChanged: (v) {
                  setState(() => _viewModel.antiguedadMeses = v.toInt());
                },
              ),
            ),
            const Text('120',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 12)),
          ],
        ),
        Center(
          child: Text(
            '${_viewModel.antiguedadMeses} meses',
            style: const TextStyle(
              color: AppTheme.rojo,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _campo('Ingresos Estimados (S/.) *', _ingresosCtrl, Icons.attach_money,
            keyboardType: TextInputType.number,
            onChanged: (v) =>
                _viewModel.ingresosEstimados = double.tryParse(v) ?? 0),
        _campo('Gastos Mensuales (S/.)', _gastosCtrl, Icons.money_off,
            keyboardType: TextInputType.number,
            onChanged: (v) =>
                _viewModel.gastosMensuales = double.tryParse(v) ?? 0),
        _campo('Patrimonio Estimado (S/.)', _patrimonioCtrl, Icons.account_balance,
            keyboardType: TextInputType.number,
            onChanged: (v) =>
                _viewModel.patrimonioEstimado = double.tryParse(v) ?? 0),
        _campo('Destino del Crédito', _destinoCtrl, Icons.description,
            maxLines: 2,
            onChanged: (v) => _viewModel.destinoCredito = v),
      ],
    );
  }

  // --- PASO 3: Condiciones del crédito ---
  Widget _paso3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulopaso('Condiciones del Crédito', Icons.calculate),
        const SizedBox(height: 16),

        // Monto
        const Text(
          'Monto Solicitado',
          style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
        ),
        Row(
          children: [
            const Text('S/.500',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 11)),
            Expanded(
              child: Slider(
                value: _viewModel.montoSolicitado,
                min: 500,
                max: 150000,
                divisions: 299,
                activeColor: AppTheme.rojo,
                inactiveColor: AppTheme.grisMedio,
                onChanged: (v) {
                  setState(() => _viewModel.montoSolicitado = v);
                },
              ),
            ),
            const Text('S/.150K',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 11)),
          ],
        ),
        Center(
          child: Text(
            'S/. ${_viewModel.montoSolicitado.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppTheme.rojo,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Plazo
        const Text(
          'Plazo',
          style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _viewModel.plazosDisponibles.map((plazo) {
            final seleccionado = plazo == _viewModel.plazoMeses;
            return GestureDetector(
              onTap: () => setState(() => _viewModel.plazoMeses = plazo),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: seleccionado ? AppTheme.rojo : AppTheme.grisMedio,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$plazo m',
                  style: TextStyle(
                    color: seleccionado
                        ? AppTheme.blanco
                        : AppTheme.grisTexto,
                    fontWeight: seleccionado
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Dropdowns
        _dropdown('Moneda', ['PEN', 'USD'], _viewModel.moneda,
            (v) => setState(() => _viewModel.moneda = v!)),
        const SizedBox(height: 12),
        _dropdown('Tipo de Cuota', _viewModel.tiposCuota,
            _viewModel.tipoCuota,
            (v) => setState(() => _viewModel.tipoCuota = v!)),
        const SizedBox(height: 12),
        _dropdown('Garantía', _viewModel.garantias, _viewModel.garantia,
            (v) => setState(() => _viewModel.garantia = v!)),
        const SizedBox(height: 20),

        // Simulador
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.grisMedio,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.rojo.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              const Text(
                'Simulación de Cuota',
                style: TextStyle(
                  color: AppTheme.blanco,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _indicadorSimulador(
                    'Cuota mensual',
                    'S/. ${_viewModel.cuotaMensual.toStringAsFixed(2)}',
                    AppTheme.rojo,
                  ),
                  _indicadorSimulador(
                    'Total a pagar',
                    'S/. ${_viewModel.totalPagar.toStringAsFixed(2)}',
                    Colors.orange,
                  ),
                  _indicadorSimulador(
                    'Costo financiero',
                    'S/. ${_viewModel.costoFinanciero.toStringAsFixed(2)}',
                    Colors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'TEA: ${_viewModel.tea}%',
                style: const TextStyle(
                  color: AppTheme.grisTexto,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- PASO 4: Confirmación ---
Widget _paso4() {
  if (_viewModel.enviado) return _confirmacionEnvio();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _titulopaso('Confirmación', Icons.check_circle),
      const SizedBox(height: 16),

      _tarjetaResumen('Solicitante', [
        'Nombres: ${_viewModel.nombres} ${_viewModel.apellidos}',
        'DNI: ${_viewModel.documento}',
        'Teléfono: ${_viewModel.telefono}',
        'Estado civil: ${_viewModel.estadoCivil}',
      ]),
      const SizedBox(height: 12),

      _tarjetaResumen('Negocio', [
        'Nombre: ${_viewModel.nombreNegocio}',
        'Tipo: ${_viewModel.tipoNegocio}',
        'Dirección: ${_viewModel.direccionNegocio}',
        'Antigüedad: ${_viewModel.antiguedadMeses} meses',
        'Ingresos: S/. ${_viewModel.ingresosEstimados.toStringAsFixed(2)}',
      ]),
      const SizedBox(height: 12),

      _tarjetaResumen('Condiciones del Crédito', [
        'Monto: S/. ${_viewModel.montoSolicitado.toStringAsFixed(2)}',
        'Plazo: ${_viewModel.plazoMeses} meses',
        'Cuota estimada: S/. ${_viewModel.cuotaMensual.toStringAsFixed(2)}',
        'TEA: ${_viewModel.tea}%',
        'Garantía: ${_viewModel.garantia}',
      ]),
      const SizedBox(height: 20),

      // Declaración
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.grisMedio,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.rojo),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.rojo),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'El cliente declara que los datos proporcionados son veraces y correctos.',
                style: TextStyle(
                  color: AppTheme.blanco,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),

      // ✅ PRIMERO: Botón enviar
      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _viewModel.isLoading
              ? null
              : () async {
                  await _viewModel.enviarSolicitud();
                  // Mostrar éxito y luego opción de buró
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ Solicitud creada. Ahora puedes consultar buró.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
          icon: _viewModel.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AppTheme.blanco,
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.send),
          label: Text(
            _viewModel.isLoading ? 'Enviando...' : 'Crear Solicitud',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.rojo,
            foregroundColor: AppTheme.blanco,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),

      // ✅ DESPUÉS: Botón consultar buró (solo si ya hay solicitudId)
      if (_viewModel.solicitudId != null)
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () {
              print('🔍 Botón buró presionado - ID: ${_viewModel.solicitudId}');
              Navigator.pushNamed(
                context,
                '/buro',
                arguments: {
                  'solicitudId': _viewModel.solicitudId,
                },
              );
            },
            icon: const Icon(Icons.security),
            label: const Text('Consultar Buró (Opcional)'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.blanco,
              side: const BorderSide(color: AppTheme.blanco),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
    ],
  );
}

Widget _confirmacionEnvio() {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.check_circle, color: Colors.green, size: 80),
        const SizedBox(height: 20),
        const Text(
          '¡Solicitud Enviada!',
          style: TextStyle(
            color: AppTheme.blanco,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Número de expediente:',
          style: TextStyle(color: AppTheme.grisTexto),
        ),
        const SizedBox(height: 8),
        Text(
          _viewModel.numeroExpediente ?? '',
          style: const TextStyle(
            color: AppTheme.rojo,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),

        // 🔥 BOTÓN CONSULTAR BURÓ (se muestra si ya hay solicitudId)
        if (_viewModel.solicitudId != null) ...[
          SizedBox(
            width: 200,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                print('🔍 Botón buró presionado - ID: ${_viewModel.solicitudId}');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BuroScreen(
                      solicitudId: _viewModel.solicitudId,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.security),
              label: const Text('Consultar Buró (Opcional)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.blanco,
                side: const BorderSide(color: AppTheme.blanco),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Botón para ir a documentos
        SizedBox(
          width: 200,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              if (_viewModel.solicitudId != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DocumentosScreen(
                      solicitudId: _viewModel.solicitudId!,
                      clienteNombre: '${_viewModel.nombres} ${_viewModel.apellidos}',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Error: No se pudo obtener el ID de la solicitud'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.rojo,
              foregroundColor: AppTheme.blanco,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Continuar con Documentos'),
          ),
        ),
        const SizedBox(height: 15),
        TextButton(
          onPressed: () {
            _viewModel.limpiar();
            Navigator.pop(context);
          },
          child: const Text(
            'Volver a la Cartera',
            style: TextStyle(color: AppTheme.grisTexto),
          ),
        ),
      ],
    ),
  );
}

  Widget _botonesNavegacion() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.grisMedio,
      child: Row(
        children: [
          if (_viewModel.pasoActual > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _viewModel.retrocederPaso,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.blanco,
                  side: const BorderSide(color: AppTheme.blanco),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Anterior'),
              ),
            ),
          if (_viewModel.pasoActual > 0) const SizedBox(width: 12),
          if (_viewModel.pasoActual < 3)
            Expanded(
              child: ElevatedButton(
                onPressed: _viewModel.avanzarPaso,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.rojo,
                  foregroundColor: AppTheme.blanco,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Siguiente'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _titulopaso(String titulo, IconData icono) {
    return Row(
      children: [
        Icon(icono, color: AppTheme.rojo, size: 24),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: const TextStyle(
            color: AppTheme.blanco,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _campo(
    String label,
    TextEditingController controller,
    IconData icono, {
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.grisTexto, fontSize: 13),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          maxLines: maxLines,
          style: const TextStyle(color: AppTheme.blanco),
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(icono, color: AppTheme.rojo),
            filled: true,
            fillColor: AppTheme.grisMedio,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.rojo, width: 2),
            ),
            counterStyle:
                const TextStyle(color: AppTheme.grisTexto),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _dropdown(String label, List<dynamic> opciones, dynamic valorActual,
      Function(dynamic) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.grisTexto, fontSize: 13),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppTheme.grisMedio,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              value: valorActual,
              dropdownColor: AppTheme.grisMedio,
              isExpanded: true,
              items: opciones.map((op) {
                return DropdownMenuItem(
                  value: op,
                  child: Text(
                    op.toString(),
                    style: const TextStyle(color: AppTheme.blanco),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tarjetaResumen(String titulo, List<String> datos) {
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
          Text(
            titulo,
            style: const TextStyle(
              color: AppTheme.rojo,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ...datos.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  d,
                  style: const TextStyle(
                    color: AppTheme.blanco,
                    fontSize: 13,
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _indicadorSimulador(String label, String valor, Color color) {
    return Column(
      children: [
        Text(
          valor,
          style: TextStyle(
            color: color,
            fontSize: 14,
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
    );
  }
}