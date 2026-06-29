import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../viewmodel/solicitud_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/mapa_ubicacion_widget.dart';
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
  final _fechaNacimientoCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Controladores paso 2
  final _nombreNegocioCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _ingresosCtrl = TextEditingController();
  final _gastosCtrl = TextEditingController();
  final _patrimonioCtrl = TextEditingController();
  final _destinoCtrl = TextEditingController();

  bool _argumentosCargados = false;
  bool _gpsAsesorSolicitado = false;
  final List<Offset?> _firmaPoints = [];
  bool _isDrawing = false;
  final GlobalKey _firmaKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argumentosCargados) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        if (args.containsKey('solicitudId')) {
          _viewModel.cargarBorrador(args['solicitudId']!).then((_) {
            _actualizarControladores();
          });
        } else {
          _viewModel.cargarDesdeArgumentos(args);
          _actualizarControladores();
        }
      }
      _argumentosCargados = true;
    }
  }

  void _actualizarControladores() {
    _nombresCtrl.text = _viewModel.nombres;
    _apellidosCtrl.text = _viewModel.apellidos;
    _docCtrl.text = _viewModel.documento;
    _fechaNacimientoCtrl.text = _viewModel.fechaNacimiento;
    _telefonoCtrl.text = _viewModel.telefono;
    _emailCtrl.text = _viewModel.email;
    _nombreNegocioCtrl.text = _viewModel.nombreNegocio;
    _direccionCtrl.text = _viewModel.direccionNegocio;
    _ingresosCtrl.text = _viewModel.ingresosEstimados > 0 ? _viewModel.ingresosEstimados.toStringAsFixed(0) : '';
    _gastosCtrl.text = _viewModel.gastosMensuales > 0 ? _viewModel.gastosMensuales.toStringAsFixed(0) : '';
    _patrimonioCtrl.text = _viewModel.patrimonioEstimado > 0 ? _viewModel.patrimonioEstimado.toStringAsFixed(0) : '';
    _destinoCtrl.text = _viewModel.destinoCredito;
  }

  bool _firmaEsImagenValida(String value) {
    if (value.isEmpty || value.startsWith('firma_capturada_')) return false;
    try {
      base64Decode(_cleanBase64(value));
      return true;
    } catch (_) {
      return false;
    }
  }

  String _cleanBase64(String value) {
    return value.startsWith('data:image') ? value.split(',').last : value;
  }

  Future<void> _onFirmaPointerUp() async {
    setState(() {
      _isDrawing = false;
      _firmaPoints.add(null);
    });
    await Future<void>.delayed(Duration.zero);
    if (!mounted || _firmaPoints.isEmpty) return;

    final base64 = await _captureSignatureAsBase64();
    if (base64 != null && mounted) {
      setState(() => _viewModel.firmaBase64 = base64);
    }
  }

  Future<String?> _captureSignatureAsBase64() async {
    try {
      final boundary = _firmaKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      return base64Encode(byteData.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  Widget _buildFirmaPlaceholder() {
    if (_viewModel.firmaBase64.isNotEmpty) {
      if (_firmaEsImagenValida(_viewModel.firmaBase64)) {
        return const SizedBox.shrink();
      }
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 36),
            SizedBox(height: 8),
            Text(
              'Firma registrada (vuelva a firmar para actualizar)',
              style: TextStyle(color: Colors.green, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.draw, color: AppTheme.grisTexto, size: 36),
          SizedBox(height: 8),
          Text(
            'Dibuje la firma del cliente aquí',
            style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
          ),
        ],
      ),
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
    // Si la solicitud está bloqueada (ya con el comité), mostrar solo lectura
    if (_viewModel.estaBloqueado) {
      return _buildBloqueado(context);
    }

    return PopScope(
      // Interceptar el botón físico de retroceso del dispositivo
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _mostrarDialogoRetroceso(context);
      },
      child: Scaffold(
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
              _mostrarDialogoRetroceso(context);
            }
          },
        ),
        actions: [
          if (!_viewModel.enviado)
            TextButton.icon(
              onPressed: () async {
                // Capture before async gap to avoid BuildContext-across-async-gap lint
                final messenger = ScaffoldMessenger.of(context);
                final nav = Navigator.of(context);
                await _viewModel.guardarBorrador();
                if (mounted) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('✅ Solicitud guardada como borrador'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                  nav.pop();
                }
              },
              icon: const Icon(Icons.save, color: AppTheme.blanco, size: 18),
              label: const Text(
                'Borrador',
                style: TextStyle(color: AppTheme.blanco, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),

      // Los botones van en bottomNavigationBar para que los SnackBars
      // aparezcan ENCIMA de ellos en lugar de taparlos (comportamiento nativo
      // de Material Design en Flutter).
      bottomNavigationBar: _viewModel.enviado
          ? null
          : SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Banner de error (justo encima de los botones)
                  if (_viewModel.errorMensaje != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      color: Colors.red.withValues(alpha: 0.2),
                      child: Text(
                        _viewModel.errorMensaje!,
                        style:
                            const TextStyle(color: Colors.red, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  _botonesNavegacion(),
                ],
              ),
            ),

      body: Column(
        children: [
          // --- Indicador de pasos ---
          _indicadorPasos(),
          if (!_viewModel.enviado) _barraPrioridad(),

          // --- Contenido del paso ---
          Expanded(
            child: SingleChildScrollView(
              physics: _isDrawing
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: _contenidoPaso(),
            ),
          ),
        ],
      ),
    ), // Scaffold
    ); // PopScope
  }

  /// Diálogo de retroceso durante el flujo de visita
  Future<void> _mostrarDialogoRetroceso(BuildContext context) async {
    final noTieneDatos = _viewModel.nombres.isEmpty &&
        _viewModel.apellidos.isEmpty &&
        _viewModel.documento.isEmpty &&
        _viewModel.telefono.isEmpty &&
        _viewModel.nombreNegocio.isEmpty &&
        _viewModel.direccionNegocio.isEmpty;

    if (_viewModel.solicitudId == null && noTieneDatos) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    // Capture nav and messenger before any async gap
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final resultado = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppTheme.grisMedio,
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('Salir del flujo', style: TextStyle(color: AppTheme.blanco, fontSize: 18)),
          ],
        ),
        content: const Text(
          '¿Qué deseas hacer con la solicitud en curso?\n\n'
          'Si guardas como borrador, podrás continuar después.\n'
          'Si cancelas, se perderán los datos no guardados.',
          style: TextStyle(color: AppTheme.grisTexto, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, 'continuar'),
            child: const Text('Seguir editando', style: TextStyle(color: AppTheme.grisTexto)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, 'cancelar'),
            child: const Text('Cancelar y salir', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.rojo,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(dialogCtx, 'guardar'),
            child: const Text('Guardar borrador', style: TextStyle(color: AppTheme.blanco)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (resultado == 'guardar') {
      await _viewModel.guardarBorrador();
      if (mounted) {
        messenger.showSnackBar(const SnackBar(
          content: Text('✅ Borrador guardado'),
          backgroundColor: Colors.blue,
        ));
        nav.pop();
      }
    } else if (resultado == 'cancelar') {
      nav.pop();
    }
    // 'continuar' no hace nada
  }

  /// Pantalla de solo lectura cuando la solicitud ya está con el comité
  Widget _buildBloqueado(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text('Solicitud', style: TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.blanco),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.lock, color: Colors.orange, size: 60),
                    const SizedBox(height: 16),
                    const Text(
                      'Solicitud bloqueada',
                      style: TextStyle(color: AppTheme.blanco, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _viewModel.textoEstadoBloqueo,
                      style: const TextStyle(color: Colors.orange, fontSize: 15),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _viewModel.estaCerradaPorVisita
                          ? 'Esta solicitud fue cerrada porque no se pudo reunir con el cliente.\nEl cliente deberá generar una nueva solicitud desde su app.'
                          : 'Esta solicitud ya fue enviada al comité de crédito.\nNo es posible editarla ni reenviarla.',
                      style: const TextStyle(color: AppTheme.grisTexto, fontSize: 13, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver a mis solicitudes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.rojo,
                  foregroundColor: AppTheme.blanco,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barraPrioridad() {
    const labels = {'normal': 'Normal', 'media': 'Media', 'alta': 'Alta'};
    const colors = {
      'normal': Colors.blue,
      'media': Colors.orange,
      'alta': Colors.red,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.grisOscuro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Prioridad del expediente',
            style: TextStyle(color: AppTheme.grisTexto, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: SolicitudViewModel.prioridadesDisponibles.map((p) {
              final selected = _viewModel.prioridadEtiqueta == p;
              return ChoiceChip(
                label: Text(labels[p] ?? p),
                selected: selected,
                onSelected: (_) => _viewModel.setPrioridad(p),
                selectedColor: (colors[p] ?? AppTheme.rojo).withValues(alpha: 0.25),
                backgroundColor: AppTheme.grisMedio,
                labelStyle: TextStyle(
                  color: selected ? (colors[p] ?? AppTheme.rojo) : AppTheme.grisTexto,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: selected ? (colors[p] ?? AppTheme.rojo) : Colors.white24,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _indicadorPasos() {
    final pasos = ['Solicitante', 'Negocio', 'Visita', 'Crédito', 'Confirmar'];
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
        return _pasoUbicacion();
      case 3:
        return _paso3();
      case 4:
        return _paso4();
      default:
        return _paso4();
    }
  }

  Widget _pasoUbicacion() {
    if (!_gpsAsesorSolicitado) {
      _gpsAsesorSolicitado = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _viewModel.obtenerUbicacionAsesor();
      });
    }

    final dir = _viewModel.direccionVisita.isNotEmpty
        ? _viewModel.direccionVisita
        : _viewModel.direccionNegocio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulopaso('Visita al cliente', Icons.map),
        const SizedBox(height: 8),
        const Text(
          'Revise la ubicación registrada por el cliente, trace la ruta y confirme si logró reunirse antes de continuar.',
          style: TextStyle(color: AppTheme.grisTexto, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 16),
        MapaUbicacionWidget(
          latitud: _viewModel.latitud,
          longitud: _viewModel.longitud,
          direccion: dir,
          latitudAsesor: _viewModel.latitudAsesor,
          longitudAsesor: _viewModel.longitudAsesor,
        ),
        const SizedBox(height: 20),
        if (_viewModel.visitaConfirmada == true)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Visita confirmada. Puede continuar con las condiciones del crédito.',
                    style: TextStyle(color: Colors.green, fontSize: 13),
                  ),
                ),
              ],
            ),
          )
        else ...[
          const Text(
            '¿Logró reunirse con el cliente en el domicilio/negocio?',
            style: TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _viewModel.isLoading
                      ? null
                      : () async {
                          await _viewModel.confirmarVisitaExitosa();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Visita confirmada y borrador actualizado'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Sí, me reuní'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: AppTheme.blanco,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _viewModel.isLoading ? null : () => _confirmarVisitaFallida(context),
                  icon: const Icon(Icons.close, size: 18, color: Colors.red),
                  label: const Text('No pude reunirme', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _confirmarVisitaFallida(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.grisMedio,
        title: const Text('Cerrar solicitud', style: TextStyle(color: AppTheme.blanco)),
        content: const Text(
          'Si no pudo reunirse con el cliente, la solicitud se cerrará.\n\n'
          'No podrá reabrirla hasta que el cliente genere una nueva solicitud desde su app.',
          style: TextStyle(color: AppTheme.grisTexto, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar solicitud'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final exito = await _viewModel.cerrarPorVisitaFallida();
    if (!mounted) return;
    if (exito) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud cerrada por visita no realizada'),
          backgroundColor: Colors.orange,
        ),
      );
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
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Fecha de Nacimiento *',
                  style: TextStyle(color: AppTheme.grisTexto, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _fechaNacimientoCtrl,
                readOnly: true,
                style: const TextStyle(color: AppTheme.blanco),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.calendar_today, color: AppTheme.rojo),
                  filled: true,
                  fillColor: AppTheme.grisMedio,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime(2000),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppTheme.rojo,
                            onPrimary: Colors.white,
                            surface: AppTheme.grisMedio,
                            onSurface: Colors.white,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (date != null) {
                    final str = date.toIso8601String().split('T').first;
                    setState(() {
                      _fechaNacimientoCtrl.text = str;
                      _viewModel.fechaNacimiento = str;
                    });
                  }
                },
              ),
            ],
          ),
        ),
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
            border: Border.all(color: AppTheme.rojo.withValues(alpha: 0.3)),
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

  // --- PASO 4: Confirmación + Firma + Enviar al Buró ---
Widget _paso4() {
  // Si ya se envió (guardado) muestra un mensaje de transición mientras navega
  if (_viewModel.enviado) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.rojo),
            SizedBox(height: 24),
            Text(
              'Datos guardados correctamente.\nRedirigiendo al buró...',
              style: TextStyle(color: AppTheme.grisTexto, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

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

      // --- Panel de Firma Digital ---
      const Text(
        'Firma Digital del Cliente *',
        style: TextStyle(color: AppTheme.grisTexto, fontSize: 13, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: AppTheme.grisMedio,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _viewModel.firmaBase64.isNotEmpty ? Colors.green : AppTheme.grisTexto),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: RepaintBoundary(
            key: _firmaKey,
            child: Listener(
              onPointerDown: (event) {
                setState(() {
                  _isDrawing = true;
                  _firmaPoints.add(event.localPosition);
                });
              },
              onPointerMove: (event) {
                if (!_isDrawing) return;
                setState(() => _firmaPoints.add(event.localPosition));
              },
              onPointerUp: (_) => _onFirmaPointerUp(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: SignaturePainter(_firmaPoints),
                  ),
                  if (_firmaPoints.isEmpty && _firmaEsImagenValida(_viewModel.firmaBase64))
                    Image.memory(
                      base64Decode(_cleanBase64(_viewModel.firmaBase64)),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => _buildFirmaPlaceholder(),
                    ),
                  if (_firmaPoints.isEmpty) _buildFirmaPlaceholder(),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                _firmaPoints.clear();
                _viewModel.firmaBase64 = '';
              });
            },
            icon: const Icon(Icons.clear, color: AppTheme.rojo, size: 18),
            label: const Text('Limpiar Firma', style: TextStyle(color: AppTheme.rojo)),
          ),
        ],
      ),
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

      // Alerta de firma
      if (_viewModel.firmaBase64.isEmpty)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            '⚠ Se requiere la firma digital del cliente para crear la solicitud.',
            style: TextStyle(color: Colors.orange, fontSize: 12),
          ),
        ),

      // Botón: Guardar y continuar obligatoriamente al Buró
      SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: _viewModel.isLoading || _viewModel.firmaBase64.isEmpty
              ? null
              : () async {
                  await _viewModel.enviarSolicitud();
                  if ((_viewModel.errorMensaje == null || (_viewModel.solicitudId != null && _viewModel.solicitudId!.startsWith('offline_'))) && mounted) {
                    if (_viewModel.solicitudId!.startsWith('offline_')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Guardado localmente. Continuará en modo sin conexión.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BuroScreen(
                          solicitudId: _viewModel.solicitudId,
                          enFlujoVisita: true,
                          clienteNombre: '${_viewModel.nombres} ${_viewModel.apellidos}',
                          clienteDni: _viewModel.documento,
                        ),
                      ),
                    );
                  }
                },
          icon: _viewModel.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: AppTheme.blanco, strokeWidth: 2),
                )
              : const Icon(Icons.navigate_next),
          label: Text(
            _viewModel.isLoading ? 'Guardando...' : 'Guardar y Consultar Buró →',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.rojo,
            foregroundColor: AppTheme.blanco,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      const SizedBox(height: 8),
      // Nota informativa
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue.withValues(alpha: 0.4)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue, size: 16),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Después del buró deberás tomar las fotos de documentos antes de enviar al comité.',
                style: TextStyle(color: Colors.blue, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    ],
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
          if (_viewModel.pasoActual < 4 && _viewModel.pasoActual != 2)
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
          if (_viewModel.pasoActual == 2 && _viewModel.visitaConfirmada == true) ...[
            if (_viewModel.pasoActual > 0) const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _viewModel.avanzarPaso,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.rojo,
                  foregroundColor: AppTheme.blanco,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Continuar al crédito'),
              ),
            ),
          ],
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
    // Safety: if the current value doesn't exist in the list, use null
    // to avoid Flutter's DropdownButton assertion crash.
    final safeValue = opciones.contains(valorActual) ? valorActual : null;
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
              value: safeValue,
              dropdownColor: AppTheme.grisMedio,
              isExpanded: true,
              hint: const Text('Seleccionar...', style: TextStyle(color: AppTheme.grisTexto)),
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

class SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppTheme.grisMedio,
    );

    final paint = Paint()
      ..color = AppTheme.blanco
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawCircle(points[i]!, 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(SignaturePainter oldDelegate) => true;
}