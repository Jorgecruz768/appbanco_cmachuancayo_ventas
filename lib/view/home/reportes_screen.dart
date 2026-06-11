import 'package:flutter/material.dart';
import '../../viewmodel/reportes_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final ReportesViewModel _viewModel = ReportesViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.cargarReporteMensual();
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
        title: const Text('Reporte Mensual', style: TextStyle(color: AppTheme.blanco)),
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
            const Icon(Icons.error_outline, color: AppTheme.rojo),
            const SizedBox(height: 16),
            Text(_viewModel.errorMensaje!, style: const TextStyle(color: AppTheme.blanco)),
            ElevatedButton(
              onPressed: () => _viewModel.cargarReporteMensual(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (_viewModel.productividad.isEmpty) {
      return const Center(child: Text('No hay datos del mes', style: TextStyle(color: AppTheme.grisTexto)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _viewModel.productividad.length,
      itemBuilder: (context, index) {
        final p = _viewModel.productividad[index];
        return Card(
          color: AppTheme.grisMedio,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.asesorNombre, style: const TextStyle(color: AppTheme.blanco, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _fila('Solicitudes enviadas:', '${p.enviadas}'),
                _fila('Aprobadas:', '${p.aprobadas}'),
                _fila('Desembolsadas:', '${p.desembolsadas}'),
                _fila('Monto total aprobado:', 'S/. ${p.montoTotal.toStringAsFixed(2)}'),
                _fila('Tasa de aprobación:', '${p.tasaAprobacion.toStringAsFixed(1)}%'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _fila(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.grisTexto)),
          Text(valor, style: const TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}