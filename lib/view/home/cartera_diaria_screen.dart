import 'dart:math';
import 'package:flutter/material.dart';
import '../../viewmodel/cartera_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../../utils/app_preferences.dart';
import '../../ui/widgets/caja_huancayo_logo.dart';

class CarteraDiariaScreen extends StatefulWidget {
  const CarteraDiariaScreen({super.key});

  @override
  State<CarteraDiariaScreen> createState() => _CarteraDiariaScreenState();
}

class _CarteraDiariaScreenState extends State<CarteraDiariaScreen> {
  final CarteraViewModel _viewModel = CarteraViewModel();
  bool _menuALaIzquierda = false;

  @override
  void initState() {
    super.initState();
    _viewModel.cargarDatos();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
    _cargarPreferenciaMenu();
  }

  Future<void> _cargarPreferenciaMenu() async {
    final preferencia = await AppPreferences.menuParaManoIzquierda();
    if (mounted) setState(() => _menuALaIzquierda = preferencia);
  }

  Future<void> _cambiarLadoMenu(bool manoIzquierda) async {
    await AppPreferences.setMenuParaManoIzquierda(manoIzquierda);
    if (!mounted) return;

    setState(() => _menuALaIzquierda = manoIzquierda);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          manoIzquierda
              ? 'Listo. El menú se abrirá por la izquierda, más cómodo con la mano izquierda.'
              : 'Listo. El menú se abrirá por la derecha, más cómodo con la mano derecha.',
        ),
        backgroundColor: AppTheme.grisMedio,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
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
        title: const CajaHuancayoLogo(
          variant: CajaHuancayoLogoVariant.iconOnly,
          tone: CajaHuancayoLogoTone.onDark,
          height: 36,
        ),
        centerTitle: true,
      ),
      drawer: _menuALaIzquierda ? _buildMenuDrawer() : null,
      endDrawer: _menuALaIzquierda ? null : _buildMenuDrawer(),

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

                      if (_viewModel.offlineDrafts.isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(Icons.cloud_off, color: Colors.orange, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Borradores sin conexión (${_viewModel.offlineDrafts.length})',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _viewModel.offlineDrafts.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final draft = _viewModel.offlineDrafts[idx];
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.grisMedio,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.orange.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${draft.clienteNombres} ${draft.clienteApellidos}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.blanco,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'DNI: ${draft.clienteDni} • S/ ${draft.montoSolicitado.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            color: AppTheme.grisTexto,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Giro: ${draft.tipoNegocio} • Plazo: ${draft.plazoMeses} meses',
                                          style: const TextStyle(
                                            color: AppTheme.grisTexto,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    onPressed: () async {
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (ctx) => const Center(
                                          child: CircularProgressIndicator(color: Colors.orange),
                                        ),
                                      );
                                      final exito = await _viewModel.sincronizarSolicitudOffline(draft);
                                      if (context.mounted) {
                                        Navigator.pop(context); // cerrar cargador
                                        if (exito) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('¡Solicitud sincronizada y enviada al comité con éxito!'),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(_viewModel.errorMensaje ?? 'Error al sincronizar la solicitud'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.sync, size: 16),
                                    label: const Text('Sincronizar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ],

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

  Widget _buildMenuDrawer() {
    return Drawer(
      backgroundColor: AppTheme.grisOscuro,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 20, left: 20, right: 20),
            decoration: BoxDecoration(
              color: AppTheme.rojo,
              borderRadius: BorderRadius.only(
                bottomLeft: _menuALaIzquierda ? Radius.zero : const Radius.circular(24),
                bottomRight: _menuALaIzquierda ? const Radius.circular(24) : Radius.zero,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.account_circle, size: 64, color: AppTheme.blanco),
                SizedBox(height: 12),
                Text(
                  'Menú Principal',
                  style: TextStyle(
                    color: AppTheme.blanco,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Opciones del Oficial',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.calculate,
                  title: 'Simulador rápido',
                  onTap: () {
                    Navigator.pop(context);
                    _mostrarSimuladorRapido(context);
                  },
                ),
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.person_add,
                  title: 'Nueva pre-evaluación',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/preevaluacion');
                  },
                ),
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.add_circle_outline,
                  title: 'Nueva solicitud',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/solicitud');
                  },
                ),
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.security,
                  title: 'Consulta buró',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/buro');
                  },
                ),
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.list_alt,
                  title: 'Mis solicitudes',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/mis_solicitudes');
                  },
                ),
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.warning,
                  title: 'Cartera vencida',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/cobranza');
                  },
                ),
                _crearOpcionMenu(
                  context: context,
                  icon: Icons.bar_chart,
                  title: 'Reportes',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/reportes');
                  },
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.grisTexto, height: 1),
          _buildPreferenciaMenu(),
          const Divider(color: AppTheme.grisTexto, height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _crearOpcionMenu(
              context: context,
              icon: Icons.logout,
              title: 'Cerrar sesión',
              isLogout: true,
              onTap: () {
                Navigator.pop(context);
                _viewModel.logout();
                if (mounted) Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenciaMenu() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comodidad del menú',
            style: TextStyle(
              color: AppTheme.blanco,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Elige el lado donde prefieres abrir el menú. '
            'Puedes cambiarlo cuando quieras; tu elección se guardará en este celular.',
            style: TextStyle(
              color: AppTheme.grisTexto,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _menuALaIzquierda,
            activeColor: AppTheme.rojo,
            title: const Text(
              'Usar con mano izquierda',
              style: TextStyle(
                color: AppTheme.blanco,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              _menuALaIzquierda
                  ? 'Activo: el menú se abre por la izquierda.'
                  : 'Desactivado: el menú se abre por la derecha.',
              style: const TextStyle(
                color: AppTheme.grisTexto,
                fontSize: 12,
              ),
            ),
            onChanged: _cambiarLadoMenu,
          ),
        ],
      ),
    );
  }

  Widget _crearOpcionMenu({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isLogout ? AppTheme.rojo.withOpacity(0.1) : AppTheme.grisOscuro,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppTheme.rojo),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? AppTheme.rojo : AppTheme.blanco,
          fontSize: 16,
          fontWeight: isLogout ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: Icon(
        _menuALaIzquierda ? Icons.chevron_left : Icons.chevron_right,
        color: AppTheme.grisTexto,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  void _mostrarSimuladorRapido(BuildContext context) {
    double monto = 5000;
    int plazo = 12;
    double tea = 42;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.grisMedio,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final tasaMensual = pow(1 + tea / 100, 1 / 12) - 1;
          final factor = pow(1 + tasaMensual, plazo);
          final cuota = (monto * tasaMensual * factor) / (factor - 1);
          final totalPagar = cuota * plazo;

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
                  const Row(
                    children: [
                      Icon(Icons.calculate, color: AppTheme.rojo, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Simulador Rápido de Crédito',
                        style: TextStyle(
                          color: AppTheme.blanco,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Monto Solicitado', style: TextStyle(color: AppTheme.grisTexto)),
                      Text(
                        'S/. ${monto.toStringAsFixed(0)}',
                        style: const TextStyle(color: AppTheme.rojo, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  Slider(
                    value: monto,
                    min: 500,
                    max: 50000,
                    divisions: 99,
                    activeColor: AppTheme.rojo,
                    inactiveColor: AppTheme.grisOscuro,
                    onChanged: (v) {
                      setModalState(() => monto = v);
                    },
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Plazo (meses)', style: TextStyle(color: AppTheme.grisTexto)),
                      Text(
                        '$plazo meses',
                        style: const TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  Slider(
                    value: plazo.toDouble(),
                    min: 3,
                    max: 60,
                    divisions: 57,
                    activeColor: AppTheme.rojo,
                    inactiveColor: AppTheme.grisOscuro,
                    onChanged: (v) {
                      setModalState(() => plazo = v.toInt());
                    },
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TEA (%)', style: TextStyle(color: AppTheme.grisTexto)),
                      Text(
                        '${tea.toStringAsFixed(1)}%',
                        style: const TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  Slider(
                    value: tea,
                    min: 15,
                    max: 90,
                    divisions: 150,
                    activeColor: AppTheme.rojo,
                    inactiveColor: AppTheme.grisOscuro,
                    onChanged: (v) {
                      setModalState(() => tea = v);
                    },
                  ),

                  const Divider(color: AppTheme.grisTexto, height: 30),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.grisOscuro,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Cuota Mensual Estimada', style: TextStyle(color: AppTheme.grisTexto)),
                            Text(
                              'S/. ${cuota.toStringAsFixed(2)}',
                              style: const TextStyle(color: AppTheme.rojo, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total a Pagar', style: TextStyle(color: AppTheme.grisTexto)),
                            Text(
                              'S/. ${totalPagar.toStringAsFixed(2)}',
                              style: const TextStyle(color: AppTheme.blanco, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Costo Financiero (Interés)', style: TextStyle(color: AppTheme.grisTexto)),
                            Text(
                              'S/. ${(totalPagar - monto).toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.rojo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cerrar',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.blanco),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}