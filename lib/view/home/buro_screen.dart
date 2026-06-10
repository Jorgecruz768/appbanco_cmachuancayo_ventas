import 'package:flutter/material.dart';
import '../../viewmodel/buro_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class BuroScreen extends StatefulWidget {
  final String? solicitudId;  // ← NUEVO: opcional
  const BuroScreen({super.key, this.solicitudId});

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
    print('📌 BuroScreen recibió solicitudId: ${widget.solicitudId}');
    if (widget.solicitudId != null) {
      _viewModel.solicitudId = widget.solicitudId;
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
                      ? Colors.green.withOpacity(0.15)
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
                  color: Colors.red.withOpacity(0.2),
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

  Widget _mostrarResultado(ResultadoBuro r) {
    // Si está en lista negra mostrar bloqueo
    if (r.enListaNegra) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red),
        ),
        child: Column(
          children: [
            const Icon(Icons.block, color: Colors.red, size: 60),
            const SizedBox(height: 12),
            const Text(
              'CLIENTE BLOQUEADO',
              style: TextStyle(
                color: Colors.red,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              r.motivoBloqueo ?? 'Cliente en lista de restricción',
              style: const TextStyle(
                color: AppTheme.blanco,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: AppTheme.blanco,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Entendido'),
              ),
            ),
          ],
        ),
      );
    }

    // Resultado normal
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Semáforo SBS
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _viewModel
                .colorSemaforo(r.calificacionSbs)
                .withOpacity(0.15),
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
      ],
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