import 'package:flutter/material.dart';
import '../../viewmodel/buro_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import 'documentos_screen.dart';
class BuroScreen extends StatefulWidget {
  final String? solicitudId;
  /// true cuando se viene del flujo de visita (buró obligatorio antes de documentos)
  final bool enFlujoVisita;
  final String? clienteNombre;
  final String? clienteDni;
  const BuroScreen({
    super.key,
    this.solicitudId,
    this.enFlujoVisita = false,
    this.clienteNombre,
    this.clienteDni,
  });

  @override
  State<BuroScreen> createState() => _BuroScreenState();
}

class _BuroScreenState extends State<BuroScreen> {
  final BuroViewModel _viewModel = BuroViewModel();
  final TextEditingController _dniCtrl = TextEditingController();
  final TextEditingController _nombreCtrl = TextEditingController();

  // Simulador de firma simple
  bool _firmaConfirmada = false;

  @override
  void initState() {
    super.initState();
    if (widget.solicitudId != null) {
      _viewModel.solicitudId = widget.solicitudId;
    }
    // Pre-rellenar el DNI si viene del flujo de visita
    if (widget.clienteDni != null && widget.clienteDni!.isNotEmpty) {
      _dniCtrl.text = widget.clienteDni!;
      _viewModel.dniConsultado = widget.clienteDni!;
    }
    if (widget.clienteNombre != null && widget.clienteNombre!.isNotEmpty) {
      _nombreCtrl.text = widget.clienteNombre!;
      _viewModel.clienteNombre = widget.clienteNombre!;
    }
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _dniCtrl.dispose();
    _nombreCtrl.dispose();
    super.dispose();
  }

  void _mostrarConsentimiento() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.grisMedio,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
                const Text(
                  'Autorización de Consulta',
                  style: TextStyle(
                    color: AppTheme.blanco,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.grisOscuro,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'De conformidad con la Ley N° 29733 - Ley de Protección '
                    'de Datos Personales, autorizo a Caja Huancayo a consultar '
                    'mi historial crediticio en las centrales de riesgo '
                    'autorizadas por la SBS, con la finalidad de evaluar '
                    'mi solicitud de crédito. Esta consulta quedará registrada '
                    'como evidencia de auditoría.',
                    style: TextStyle(
                      color: AppTheme.grisTexto,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Simulador de firma
                const Text(
                  'Firma del cliente:',
                  style: TextStyle(
                    color: AppTheme.blanco,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    setModalState(() => _firmaConfirmada = true);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.grisOscuro,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _firmaConfirmada
                            ? Colors.green
                            : AppTheme.grisTexto,
                      ),
                    ),
                    child: _firmaConfirmada
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green, size: 40),
                              SizedBox(height: 8),
                              Text(
                                'Firma registrada',
                                style: TextStyle(color: Colors.green),
                              ),
                            ],
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.touch_app,
                                  color: AppTheme.grisTexto, size: 40),
                              SizedBox(height: 8),
                              Text(
                                'Toca aquí para firmar',
                                style:
                                    TextStyle(color: AppTheme.grisTexto),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _firmaConfirmada
                        ? () {
                            Navigator.pop(context);
                            _viewModel.confirmarConsentimiento(
                                'firma_simulada_${DateTime.now().millisecondsSinceEpoch}');
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.rojo,
                      foregroundColor: AppTheme.blanco,
                      disabledBackgroundColor: Colors.grey[700],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Confirmar y Consultar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
        backgroundColor: AppTheme.grisOscuro,
        title: const Text(
          'Consulta de Buró',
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // --- Banner flujo de visita ---
            if (widget.enFlujoVisita) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.6)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_clock, color: Colors.orange, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Paso obligatorio: debes completar la consulta de buró antes de continuar con la toma de fotos.',
                        style: TextStyle(color: Colors.orange, fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // --- Header ---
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
                    'Central de Riesgo',
                    style: TextStyle(
                      color: AppTheme.blanco,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Consulta simulada — Entorno académico',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- Formulario ---
            if (!_viewModel.consultaRealizada) ...[
              const Text(
                'DNI del Cliente *',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _dniCtrl,
                keyboardType: TextInputType.number,
                maxLength: 8,
                style: const TextStyle(color: AppTheme.blanco),
                onChanged: (v) {
                  _viewModel.dniConsultado = v;
                  setState(() {});  // ← AGREGAR ESTA LÍNEA
                },
                decoration: InputDecoration(
                  hintText: '8 dígitos',
                  hintStyle: const TextStyle(color: AppTheme.grisTexto),
                  prefixIcon: const Icon(Icons.badge, color: AppTheme.rojo),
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
                  counterStyle: const TextStyle(color: AppTheme.grisTexto),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Nombre del Cliente',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nombreCtrl,
                style: const TextStyle(color: AppTheme.blanco),
                onChanged: (v) => _viewModel.clienteNombre = v,
                decoration: InputDecoration(
                  hintText: 'Nombre completo',
                  hintStyle:
                      const TextStyle(color: AppTheme.grisTexto),
                  prefixIcon:
                      const Icon(Icons.person, color: AppTheme.rojo),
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
                ),
              ),
              const SizedBox(height: 20),

              // --- Estado consentimiento ---
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _viewModel.consentimientoDado
                      ? Colors.green.withValues(alpha: 0.15)
                      : AppTheme.grisMedio,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _viewModel.consentimientoDado
                        ? Colors.green
                        : Colors.grey[700]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _viewModel.consentimientoDado
                          ? Icons.check_circle
                          : Icons.info_outline,
                      color: _viewModel.consentimientoDado
                          ? Colors.green
                          : AppTheme.grisTexto,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _viewModel.consentimientoDado
                            ? 'Consentimiento firmado ✓'
                            : 'Se requiere consentimiento del cliente antes de consultar',
                        style: TextStyle(
                          color: _viewModel.consentimientoDado
                              ? Colors.green
                              : AppTheme.grisTexto,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- Botones ---
              if (!_viewModel.consentimientoDado)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _dniCtrl.text.length == 8
                        ? _mostrarConsentimiento
                        : null,
                    icon: const Icon(Icons.draw),
                    label: const Text('Obtener Consentimiento'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.blanco,
                      side: const BorderSide(color: AppTheme.blanco),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

              if (_viewModel.consentimientoDado) ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _viewModel.isLoading
                        ? null
                        : () => _viewModel.consultarBuro(),
                    icon: _viewModel.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: AppTheme.blanco,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.search),
                    label: Text(
                      _viewModel.isLoading
                          ? 'Consultando...'
                          : 'Consultar Central de Riesgo',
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
              ],
            ],

            // --- Error ---
            if (_viewModel.errorMensaje != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _viewModel.errorMensaje!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],

            // --- Resultado ---
            if (_viewModel.resultado != null) ...[
              const SizedBox(height: 20),
              _mostrarResultado(_viewModel.resultado!),
            ],
          ],
        ),
      ),
    );
  }

  void _continuarADocumentos() {
    if (widget.solicitudId == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentosScreen(
          solicitudId: widget.solicitudId!,
          clienteNombre: widget.clienteNombre ?? '',
        ),
      ),
    );
  }

  Widget _mostrarResultado(ResultadoBuro r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (r.bloqueaFlujo || r.enListaNegra) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.red),
            ),
            child: Column(
              children: [
                const Icon(Icons.block, color: Colors.red, size: 48),
                const SizedBox(height: 8),
                const Text(
                  'SOLICITUD BLOQUEADA — RECHAZO AUTOMÁTICO',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  r.motivoBloqueo ?? 'Cliente registrado en lista de inhabilitados SBS',
                  style: const TextStyle(color: AppTheme.blanco, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'No puede continuar con el flujo de solicitud. El expediente quedó rechazado automáticamente.',
                  style: TextStyle(color: AppTheme.grisTexto, fontSize: 12, height: 1.4),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver al expediente'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.grisMedio,
                foregroundColor: AppTheme.blanco,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ] else ...[        // Semáforo SBS
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _viewModel
                .colorSemaforo(r.calificacionSbs)
                .withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _viewModel.colorSemaforo(r.calificacionSbs),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color:
                      _viewModel.colorSemaforo(r.calificacionSbs),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check,
                    color: AppTheme.blanco, size: 28),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Calificación SBS',
                    style: TextStyle(
                      color: AppTheme.grisTexto,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    r.calificacionSbs,
                    style: TextStyle(
                      color: _viewModel
                          .colorSemaforo(r.calificacionSbs),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Indicadores
        Row(
          children: [
            Expanded(
              child: _miniTarjeta(
                'Entidades',
                '${r.entidadesConDeuda}',
                AppTheme.blanco,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _miniTarjeta(
                'Deuda total',
                'S/. ${r.deudaTotalPen.toStringAsFixed(0)}',
                AppTheme.rojo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _miniTarjeta(
                'Días mora',
                '${r.diasMayorMora}',
                r.diasMayorMora > 0 ? Colors.orange : Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Interpretación automática
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.grisMedio,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome,
                      color: AppTheme.rojo, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Interpretación automática',
                    style: TextStyle(
                      color: AppTheme.blanco,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                r.interpretacion,
                style: const TextStyle(
                  color: AppTheme.grisTexto,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Botón nueva consulta
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _viewModel.consultaRealizada = false;
                _viewModel.resultado = null;
                _viewModel.consentimientoDado = false;
                _firmaConfirmada = false;
                _dniCtrl.clear();
                _nombreCtrl.clear();
              });
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Nueva Consulta'),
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

        // --- Botón continuar solo si NO está bloqueado ---
        if (widget.enFlujoVisita && widget.solicitudId != null && !r.bloqueaFlujo && !r.enListaNegra)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _continuarADocumentos,
              icon: const Icon(Icons.camera_alt),
              label: const Text(
                'Continuar → Tomar Fotos de Documentos',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: AppTheme.blanco,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ], // Close the else ...[ array
      ], // Close the children: [ array
    );
  }

  Widget _miniTarjeta(String label, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: TextStyle(
              color: color,
              fontSize: 16,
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