import 'package:flutter/material.dart';
import '../../viewmodel/cartera_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class CarteraDiariaScreen extends StatefulWidget {
  const CarteraDiariaScreen({super.key});

  @override
  State<CarteraDiariaScreen> createState() => _CarteraDiariaScreenState();
}

class _CarteraDiariaScreenState extends State<CarteraDiariaScreen> {
  final CarteraViewModel _viewModel = CarteraViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.cargarDatos();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Color _colorTipo(String tipo) {
    switch (tipo) {
      case 'RENOVACION':
        return Colors.blue;
      case 'AMPLIACION':
        return Colors.green;
      case 'NUEVA_SOLICITUD':
        return Colors.orange;
      case 'SEGUIMIENTO':
        return Colors.grey;
      case 'RECUPERACION_MORA':
        return Colors.red;
      case 'DESERTOR':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _colorEstado(String estado) {
    return estado == 'visitado' ? Colors.green : Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      appBar: AppBar(
  backgroundColor: AppTheme.grisOscuro,
  title: const Text(
    'Caja Huancayo',
    style: TextStyle(
      color: AppTheme.blanco,
      fontWeight: FontWeight.bold,
    ),
  ),
  centerTitle: true,
  actions: [
    PopupMenuButton<String>(
      icon: const Icon(Icons.menu, color: AppTheme.blanco),
      onSelected: (value) {
        switch (value) {
          case 'preevaluacion':
            Navigator.pushNamed(context, '/preevaluacion');
            break;
          case 'solicitud':
            Navigator.pushNamed(context, '/solicitud');
            break;
          case 'buro':
            Navigator.pushNamed(context, '/buro');
            break;
          case 'mis_solicitudes':
            Navigator.pushNamed(context, '/mis_solicitudes');
            break;
          case 'cobranza':
            Navigator.pushNamed(context, '/cobranza');
            break;
          case 'reportes':
            Navigator.pushNamed(context, '/reportes');
            break;
          case 'logout':
            _viewModel.logout();
            if (mounted) Navigator.pushReplacementNamed(context, '/');
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'preevaluacion',
          child: Row(
            children: [
              Icon(Icons.person_add, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Nueva pre-evaluación'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'solicitud',
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Nueva solicitud'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'buro',
          child: Row(
            children: [
              Icon(Icons.security, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Consulta buró'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'mis_solicitudes',
          child: Row(
            children: [
              Icon(Icons.list_alt, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Mis solicitudes'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'cobranza',
          child: Row(
            children: [
              Icon(Icons.warning, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Cartera vencida'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'reportes',
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Reportes'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: AppTheme.rojo),
              SizedBox(width: 12),
              Text('Cerrar sesión'),
            ],
          ),
        ),
      ],
    ),
  ],
),

      body: _viewModel.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.rojo),
            )
          : _viewModel.errorMensaje != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.rojo, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        _viewModel.errorMensaje!,
                        style: const TextStyle(color: AppTheme.blanco),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _viewModel.cargarDatos(),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // --- Header oficial ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.rojo,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Oficial de Crédito',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              _viewModel.nombreOficial,
                              style: const TextStyle(
                                color: AppTheme.blanco,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Código: ${_viewModel.codigoOficial}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Fecha: ${_viewModel.fechaHoy}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- Indicadores ---
                      Row(
                        children: [
                          Expanded(
                            child: _tarjetaIndicador(
                              '${_viewModel.totalVisitas}',
                              'Total',
                              AppTheme.blanco,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _tarjetaIndicador(
                              '${_viewModel.visitados}',
                              'Visitados',
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _tarjetaIndicador(
                              '${_viewModel.pendientes}',
                              'Pendientes',
                              Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // --- Barra de progreso ---
                      if (_viewModel.totalVisitas > 0) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Avance del día',
                              style: TextStyle(
                                color: AppTheme.blanco,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              '${((_viewModel.visitados / _viewModel.totalVisitas) * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: AppTheme.rojo,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: _viewModel.visitados / _viewModel.totalVisitas,
                          backgroundColor: AppTheme.grisMedio,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(AppTheme.rojo),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // --- Filtros ---
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            FilterChip(
                              label: const Text('Todos'),
                              selected: _viewModel.filtroActual == 'Todos',
                              onSelected: (_) => _viewModel.setFiltro('Todos'),
                              backgroundColor: AppTheme.grisMedio,
                              selectedColor: AppTheme.rojo,
                              labelStyle: TextStyle(
                                color: _viewModel.filtroActual == 'Todos' ? AppTheme.blanco : AppTheme.grisTexto,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Renovaciones'),
                              selected: _viewModel.filtroActual == 'Renovaciones',
                              onSelected: (_) => _viewModel.setFiltro('Renovaciones'),
                              backgroundColor: AppTheme.grisMedio,
                              selectedColor: AppTheme.rojo,
                              labelStyle: TextStyle(
                                color: _viewModel.filtroActual == 'Renovaciones' ? AppTheme.blanco : AppTheme.grisTexto,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Nuevas'),
                              selected: _viewModel.filtroActual == 'Nuevas',
                              onSelected: (_) => _viewModel.setFiltro('Nuevas'),
                              backgroundColor: AppTheme.grisMedio,
                              selectedColor: AppTheme.rojo,
                              labelStyle: TextStyle(
                                color: _viewModel.filtroActual == 'Nuevas' ? AppTheme.blanco : AppTheme.grisTexto,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('En mora'),
                              selected: _viewModel.filtroActual == 'En mora',
                              onSelected: (_) => _viewModel.setFiltro('En mora'),
                              backgroundColor: AppTheme.grisMedio,
                              selectedColor: AppTheme.rojo,
                              labelStyle: TextStyle(
                                color: _viewModel.filtroActual == 'En mora' ? AppTheme.blanco : AppTheme.grisTexto,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Visitados'),
                              selected: _viewModel.filtroActual == 'Visitados',
                              onSelected: (_) => _viewModel.setFiltro('Visitados'),
                              backgroundColor: AppTheme.grisMedio,
                              selectedColor: AppTheme.rojo,
                              labelStyle: TextStyle(
                                color: _viewModel.filtroActual == 'Visitados' ? AppTheme.blanco : AppTheme.grisTexto,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // --- Búsqueda ---
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 8),
                        child: TextField(
                          style: const TextStyle(color: AppTheme.blanco),
                          decoration: InputDecoration(
                            hintText: 'Buscar por nombre o DNI...',
                            hintStyle: const TextStyle(color: AppTheme.grisTexto),
                            prefixIcon: const Icon(Icons.search, color: AppTheme.rojo),
                            filled: true,
                            fillColor: AppTheme.grisMedio,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) {
                            _viewModel.setBusqueda(value);
                          },
                        ),
                      ),
                      const SizedBox(height: 8),

                      // --- Título lista ---
                      const Text(
                        'Cartera del Día',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.blanco,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // --- Lista de clientes ---
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _viewModel.clientesFiltrados.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final cliente = _viewModel.clientesFiltrados[index];
                          final esVisitado = cliente.estado == 'visitado';

                          return GestureDetector(
                            onTap: () {
                              print('ID del cliente: "${cliente.id}"');
                              print('Longitud: ${cliente.id.length}');
                              print('Primer caracter: "${cliente.id[0]}"');
                              
                              Navigator.pushNamed(
                                context,
                                '/ficha',
                                arguments: {
                                  'clienteId': cliente.id,
                                  'nombreCliente': cliente.nombre,
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: esVisitado
                                    ? AppTheme.grisMedio.withValues(alpha: 0.5)
                                    : AppTheme.grisMedio,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  // --- Avatar ---
                                  CircleAvatar(
                                    backgroundColor: esVisitado
                                        ? Colors.grey
                                        : AppTheme.rojo,
                                    child: esVisitado
                                        ? const Icon(Icons.check,
                                            color: AppTheme.blanco)
                                        : Text(
                                            cliente.nombre[0],
                                            style: const TextStyle(
                                              color: AppTheme.blanco,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 12),

                                  // --- Info ---
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cliente.nombre,
                                          style: TextStyle(
                                            color: esVisitado
                                                ? Colors.grey
                                                : AppTheme.blanco,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'DNI: ***${cliente.dni.substring(cliente.dni.length - 3)} · ${cliente.distrito}',
                                          style: const TextStyle(
                                            color: AppTheme.grisTexto,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _colorTipo(cliente.tipoGestion)
                                                    .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                cliente.tipoGestion
                                                    .replaceAll('_', ' '),
                                                style: TextStyle(
                                                  color: _colorTipo(
                                                      cliente.tipoGestion),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _colorEstado(cliente.estado)
                                                    .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                cliente.estado.toUpperCase(),
                                                style: TextStyle(
                                                  color: _colorEstado(
                                                      cliente.estado),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // --- Prioridad ---
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cliente.prioridad == 'alta'
                                              ? AppTheme.rojo.withValues(alpha: 0.2)
                                              : cliente.prioridad == 'media'
                                                  ? Colors.orange.withValues(alpha: 0.2)
                                                  : Colors.grey.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          cliente.prioridad.toUpperCase(),
                                          style: TextStyle(
                                            color: cliente.prioridad == 'alta'
                                                ? AppTheme.rojo
                                                : cliente.prioridad == 'media'
                                                    ? Colors.orange
                                                    : Colors.grey,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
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
                    ],
                  ),
                ),
    );
  }

  Widget _tarjetaIndicador(String valor, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.grisTexto,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}