import 'package:flutter/material.dart';
import '../../viewmodel/estado_solicitudes_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import 'detalle_solicitud_screen.dart';  // ← Importar la pantalla de detalle

class EstadoSolicitudesScreen extends StatefulWidget {
  const EstadoSolicitudesScreen({super.key});

  @override
  State<EstadoSolicitudesScreen> createState() => _EstadoSolicitudesScreenState();
}

class _EstadoSolicitudesScreenState extends State<EstadoSolicitudesScreen> {
  final EstadoSolicitudesViewModel _viewModel = EstadoSolicitudesViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.cargarSolicitudes();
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
          'Mis Solicitudes',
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
              onPressed: () => _viewModel.cargarSolicitudes(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        _filtros(),
        Expanded(child: _listaSolicitudes()),
      ],
    );
  }

  Widget _filtros() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _viewModel.estadoDisplay.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(entry.value),
              selected: _viewModel.filtroEstado == entry.key,
              onSelected: (_) => _viewModel.setFiltro(entry.key),
              backgroundColor: AppTheme.grisMedio,
              selectedColor: AppTheme.rojo,
              labelStyle: TextStyle(
                color: _viewModel.filtroEstado == entry.key ? AppTheme.blanco : AppTheme.grisTexto,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _listaSolicitudes() {
    if (_viewModel.solicitudesFiltradas.isEmpty) {
      return const Center(
        child: Text('No hay solicitudes', style: TextStyle(color: AppTheme.grisTexto)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _viewModel.solicitudesFiltradas.length,
      itemBuilder: (context, index) {
        final s = _viewModel.solicitudesFiltradas[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: AppTheme.grisMedio,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            onTap: () {
              // ✅ Navegar a la pantalla de detalle
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetalleSolicitudScreen(solicitudId: s.id),
                ),
              );
            },
            title: Text(
              s.clienteNombre,
              style: const TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Expediente: ${s.numeroExpediente}', style: const TextStyle(color: AppTheme.grisTexto)),
                Text('Monto: S/. ${s.montoSolicitado.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.grisTexto)),
                Text('Fecha: ${_formatDate(s.createdAt)}', style: const TextStyle(color: AppTheme.grisTexto)),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _viewModel.colorEstado(s.estado).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _estadoTexto(s.estado),
                style: TextStyle(color: _viewModel.colorEstado(s.estado), fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }

  String _estadoTexto(String estado) {
    switch (estado) {
      case 'recibido_comite': return 'Recibido';
      case 'en_evaluacion': return 'En evaluación';
      case 'aprobado': return 'Aprobado';
      case 'rechazado': return 'Rechazado';
      case 'desembolsado': return 'Desembolsado';
      default: return estado;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}