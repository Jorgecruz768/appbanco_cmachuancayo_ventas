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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
          bottom: const TabBar(
            indicatorColor: AppTheme.rojo,
            labelColor: AppTheme.blanco,
            unselectedLabelColor: AppTheme.grisTexto,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Asignadas a Mí'),
              Tab(text: 'Bandeja Clientes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBody(false),
            _buildBody(true),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(bool isBandejaClientes) {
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
    if (isBandejaClientes) {
      return _listaBandejaClientes();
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

  Widget _listaBandejaClientes() {
    if (_viewModel.solicitudesClientes.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox, color: AppTheme.grisTexto, size: 48),
              SizedBox(height: 16),
              Text(
                'No hay solicitudes pendientes de clientes',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _viewModel.solicitudesClientes.length,
      itemBuilder: (context, index) {
        final s = _viewModel.solicitudesClientes[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: AppTheme.grisMedio,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            onTap: () => _confirmarAtenderSolicitud(s),
            title: Text(
              s.clienteNombre,
              style: const TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Expediente: ${s.numeroExpediente}', style: const TextStyle(color: AppTheme.grisTexto)),
                Text('Monto solicitado: S/. ${s.montoSolicitado.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.grisTexto)),
                Text('Fecha de envío: ${_formatDate(s.createdAt)}', style: const TextStyle(color: AppTheme.grisTexto)),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.rojo.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.rojo.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.touch_app, color: AppTheme.rojo, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Atender',
                    style: TextStyle(color: AppTheme.rojo.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmarAtenderSolicitud(SolicitudResumen s) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.grisMedio,
        title: const Text('Atender Solicitud', style: TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold)),
        content: Text(
          '¿Deseas atender la solicitud de ${s.clienteNombre} por un monto de S/. ${s.montoSolicitado.toStringAsFixed(2)}?\n\nAl aceptar, esta solicitud será asignada a tu cartera como borrador para que completes sus datos y captures firmas/documentos.',
          style: const TextStyle(color: AppTheme.grisTexto),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar', style: TextStyle(color: AppTheme.grisTexto)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.rojo,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(dialogContext); // Close dialog with its own context
              final exito = await _viewModel.atenderSolicitudCliente(s.id);
              if (exito && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Solicitud asignada con éxito. Abriendo expediente...'),
                    backgroundColor: Colors.green,
                  ),
                );
                // Navegar inmediatamente a la solicitud usando el context principal
                Navigator.pushNamed(
                  context,
                  '/solicitud',
                  arguments: {
                    'solicitudId': s.id,
                  },
                ).then((_) {
                  _viewModel.cargarSolicitudes();
                });
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(_viewModel.errorMensaje ?? 'Error al asignar solicitud'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Atender', style: TextStyle(color: AppTheme.blanco)),
          ),
        ],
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
              if (s.estado == 'borrador') {
                Navigator.pushNamed(
                  context,
                  '/solicitud',
                  arguments: {
                    'solicitudId': s.id,
                  },
                ).then((_) {
                  _viewModel.cargarSolicitudes();
                });
              } else if (s.estado == 'cerrada_sin_visita') {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppTheme.grisMedio,
                    title: const Text('Solicitud cerrada', style: TextStyle(color: AppTheme.blanco)),
                    content: const Text(
                      'Esta solicitud se cerró porque no se pudo concretar la visita.\n\nEl cliente debe generar una nueva solicitud desde su app.',
                      style: TextStyle(color: AppTheme.grisTexto, height: 1.4),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Entendido')),
                    ],
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetalleSolicitudScreen(solicitudId: s.id),
                  ),
                );
              }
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
      case 'borrador': return 'Borrador';
      case 'cerrada_sin_visita': return 'Cerrada (sin visita)';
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