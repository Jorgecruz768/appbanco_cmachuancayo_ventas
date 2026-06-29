import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../viewmodel/admin_web_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/caja_huancayo_logo.dart';

class AdminWebScreen extends StatefulWidget {
  const AdminWebScreen({super.key});

  @override
  State<AdminWebScreen> createState() => _AdminWebScreenState();
}

class _AdminWebScreenState extends State<AdminWebScreen> {
  final AdminWebViewModel _viewModel = AdminWebViewModel();
  SolicitudAdminDetalle? _solicitudSeleccionada;

  // Control de autenticación web
  bool _checkingAuth = true;
  bool _isAuthenticated = false;
  bool _isAdmin = false;
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  bool _isLoadingLogin = false;
  String? _loginError;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  void _checkStatus() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      setState(() {
        _checkingAuth = false;
        _isAuthenticated = false;
        _isAdmin = false;
      });
    } else {
      try {
        final res = await Supabase.instance.client
            .from('asesores_negocio')
            .select('perfil')
            .eq('user_id', session.user.id)
            .single();
        final perfil = res['perfil'] as String?;
        setState(() {
          _checkingAuth = false;
          _isAuthenticated = true;
          _isAdmin = perfil == 'administrador';
        });
        if (_isAdmin) {
          _viewModel.cargarSolicitudes();
          _viewModel.addListener(_onViewModelChange);
        }
      } catch (e) {
        setState(() {
          _checkingAuth = false;
          _isAuthenticated = false;
          _isAdmin = false;
        });
      }
    }
  }

  void _onViewModelChange() {
    if (mounted) {
      setState(() {
        // Si hay una solicitud seleccionada, actualizar sus datos locales en memoria
        if (_solicitudSeleccionada != null) {
          try {
            final matched = _viewModel.solicitudes.firstWhere(
              (element) => element.id == _solicitudSeleccionada!.id,
            );
            _solicitudSeleccionada = matched;
          } catch (_) {
            // Si ya no existe, limpiarla
            _solicitudSeleccionada = null;
          }
        }
      });
    }
  }

  void _intentarLoginWeb() async {
    setState(() {
      _isLoadingLogin = true;
      _loginError = null;
    });

    final codigo = _codigoController.text.trim();
    final contrasena = _contrasenaController.text.trim();

    if (codigo.isEmpty || contrasena.isEmpty) {
      setState(() {
        _isLoadingLogin = false;
        _loginError = 'Por favor complete todos los campos';
      });
      return;
    }

    try {
      String email = '';
      final codigoLimpio = codigo.toUpperCase();
      if (codigoLimpio == 'AD-2024-001') {
        email = 'admin@cajahuancayo.com.pe';
      } else if (codigoLimpio == 'OC-2024-081') {
        email = 'oc20240081@cajahuancayo.com.pe';
      } else {
        email = '${codigoLimpio.toLowerCase().replaceAll('-', '')}@cajahuancayo.com.pe';
      }

      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: contrasena,
      );

      if (response.user != null) {
        final res = await Supabase.instance.client
            .from('asesores_negocio')
            .select('perfil')
            .eq('user_id', response.user!.id)
            .single();

        final perfil = res['perfil'] as String?;
        if (perfil == 'administrador') {
          setState(() {
            _isLoadingLogin = false;
            _isAuthenticated = true;
            _isAdmin = true;
          });
          _viewModel.cargarSolicitudes();
          _viewModel.addListener(_onViewModelChange);
        } else {
          await Supabase.instance.client.auth.signOut();
          setState(() {
            _isLoadingLogin = false;
            _loginError = 'Acceso denegado: esta cuenta no tiene privilegios de administrador';
          });
        }
      } else {
        setState(() {
          _isLoadingLogin = false;
          _loginError = 'Código o contraseña incorrectos';
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingLogin = false;
        _loginError = 'Error de autenticación. Verifica tus credenciales o conexión.';
      });
    }
  }

  void _logoutWeb() async {
    await Supabase.instance.client.auth.signOut();
    _viewModel.removeListener(_onViewModelChange);
    setState(() {
      _isAuthenticated = false;
      _isAdmin = false;
      _solicitudSeleccionada = null;
      _codigoController.clear();
      _contrasenaController.clear();
    });
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    _codigoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'solicitada_cliente':
      case 'enviado':
        return Colors.amber;
      case 'borrador':
        return Colors.grey;
      case 'recibido_comite':
        return Colors.blue;
      case 'en_evaluacion':
        return Colors.orange;
      case 'aprobado':
        return Colors.green;
      case 'rechazado':
        return Colors.red;
      case 'desembolsado':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _textoEstado(String estado) {
    switch (estado) {
      case 'solicitada_cliente':
      case 'enviado':
        return 'Enviado por Cliente';
      case 'borrador':
        return 'Borrador';
      case 'recibido_comite':
        return 'Recibido Comité';
      case 'en_evaluacion':
        return 'En Evaluación';
      case 'aprobado':
        return 'Aprobado';
      case 'rechazado':
        return 'Rechazado';
      case 'desembolsado':
        return 'Desembolsado';
      default:
        return estado.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingAuth) {
      return const Scaffold(
        backgroundColor: AppTheme.grisOscuro,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.rojo),
        ),
      );
    }

    if (!_isAuthenticated || !_isAdmin) {
      return Scaffold(
        backgroundColor: AppTheme.grisOscuro,
        body: _buildWebLoginForm(),
      );
    }

    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(isDesktop),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildKPIs(),
                              const SizedBox(height: 24),
                              _buildFiltersAndTable(),
                            ],
                          ),
                        ),
                        if (_solicitudSeleccionada != null) ...[
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 800,
                              decoration: BoxDecoration(
                                color: AppTheme.grisMedio,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: _buildDetailPanel(),
                            ),
                          )
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebLoginForm() {
    return Center(
      child: Card(
        color: AppTheme.grisMedio,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                decoration: const BoxDecoration(
                  color: AppTheme.rojo,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: const Column(
                  children: [
                    CajaHuancayoLogo(
                      variant: CajaHuancayoLogoVariant.full,
                      tone: CajaHuancayoLogoTone.onRed,
                      height: 56,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Comité de Crédito - Portal Web',
                      style: TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _codigoController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Código de Administrador',
                  labelStyle: const TextStyle(color: AppTheme.grisTexto),
                  prefixIcon: const Icon(Icons.badge, color: AppTheme.rojo),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.rojo, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.grisOscuro,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contrasenaController,
                style: const TextStyle(color: Colors.white),
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  labelStyle: const TextStyle(color: AppTheme.grisTexto),
                  prefixIcon: const Icon(Icons.lock, color: AppTheme.rojo),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.rojo, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.grisOscuro,
                ),
              ),
              const SizedBox(height: 24),
              if (_loginError != null) ...[
                Text(
                  _loginError!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.rojo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isLoadingLogin ? null : _intentarLoginWeb,
                  child: _isLoadingLogin
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Ingresar al Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: AppTheme.grisMedio,
        border: Border(right: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: const CajaHuancayoLogo(
              variant: CajaHuancayoLogoVariant.full,
              tone: CajaHuancayoLogoTone.onDark,
              height: 44,
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.dashboard, color: AppTheme.rojo),
            title: const Text('Panel de Control', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {},
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.grisOscuro,
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.rojo,
                  child: const Text('CA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Carlos Admin', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('Comité de Crédito', style: TextStyle(color: AppTheme.grisTexto, fontSize: 11)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.grey, size: 18),
                  onPressed: _logoutWeb,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppTheme.grisMedio,
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (!isDesktop) ...[
                IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
              ],
              const Text(
                'Comité de Decisiones Crediticias',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.grisOscuro,
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _viewModel.cargarSolicitudes(),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Refrescar Datos'),
          )
        ],
      ),
    );
  }

  Widget _buildKPIs() {
    return Row(
      children: [
        Expanded(child: _kpiCard('Total Solicitudes', _viewModel.totalSolicitudes.toString(), Icons.folder, Colors.blue)),
        const SizedBox(width: 16),
        Expanded(child: _kpiCard('Pendientes Comité', _viewModel.totalPendientes.toString(), Icons.hourglass_empty, Colors.amber)),
        const SizedBox(width: 16),
        Expanded(child: _kpiCard('Aprobadas', _viewModel.totalAprobadas.toString(), Icons.check_circle_outline, Colors.green)),
        const SizedBox(width: 16),
        Expanded(child: _kpiCard('Rechazadas', _viewModel.totalRechazadas.toString(), Icons.cancel_outlined, Colors.red)),
        const SizedBox(width: 16),
        Expanded(child: _kpiCard('Monto Aprobado', 'S/. ${_viewModel.montoAcumuladoAprobado.toStringAsFixed(0)}', Icons.monetization_on, Colors.purple)),
      ],
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFiltersAndTable() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.grisMedio,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  onChanged: (v) => _viewModel.setQuery(v),
                  decoration: InputDecoration(
                    hintText: 'Buscar por cliente, DNI o expediente...',
                    hintStyle: const TextStyle(color: AppTheme.grisTexto),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.grisTexto),
                    filled: true,
                    fillColor: AppTheme.grisOscuro,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.rojo)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              _buildFilterDropdown(),
            ],
          ),
          const SizedBox(height: 20),
          _buildTable(),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: AppTheme.grisOscuro, borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _viewModel.filtroEstado,
          dropdownColor: AppTheme.grisOscuro,
          style: const TextStyle(color: Colors.white),
          icon: const Icon(Icons.filter_list, color: Colors.white),
          onChanged: (v) {
            if (v != null) _viewModel.setFiltro(v);
          },
          items: const [
            DropdownMenuItem(value: 'todos', child: Text('Todos los Estados')),
            DropdownMenuItem(value: 'recibido_comite', child: Text('Recibido Comité')),
            DropdownMenuItem(value: 'en_evaluacion', child: Text('En Evaluación')),
            DropdownMenuItem(value: 'aprobado', child: Text('Aprobados')),
            DropdownMenuItem(value: 'rechazado', child: Text('Rechazados')),
            DropdownMenuItem(value: 'desembolsado', child: Text('Desembolsados')),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    final list = _viewModel.solicitudesFiltradas;
    if (_viewModel.isLoading) {
      return const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator(color: AppTheme.rojo)),
      );
    }

    if (list.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text('No se encontraron solicitudes.', style: TextStyle(color: AppTheme.grisTexto))),
      );
    }

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(3),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(2),
        4: FlexColumnWidth(2),
        5: FlexColumnWidth(2),
        6: FlexColumnWidth(2),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10))),
          children: [
            _tableHeader('Expediente'),
            _tableHeader('Cliente'),
            _tableHeader('DNI'),
            _tableHeader('Monto Solicitado'),
            _tableHeader('Plazo'),
            _tableHeader('Estado'),
            _tableHeader('Acción'),
          ],
        ),
        ...list.map((s) {
          final isSelected = _solicitudSeleccionada?.id == s.id;
          return TableRow(
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.rojo.withValues(alpha: 0.08) : Colors.transparent,
              border: const Border(bottom: BorderSide(color: Colors.white10)),
            ),
            children: [
              _tableCell(s.numeroExpediente, isSelected: isSelected),
              _tableCell(s.clienteNombre, isSelected: isSelected),
              _tableCell(s.clienteDni, isSelected: isSelected),
              _tableCell('S/. ${s.montoSolicitado.toStringAsFixed(2)}', isSelected: isSelected),
              _tableCell('${s.plazoMeses} meses', isSelected: isSelected),
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _colorEstado(s.estado).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: _colorEstado(s.estado)),
                    ),
                    child: Text(
                      _textoEstado(s.estado),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _colorEstado(s.estado), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _solicitudSeleccionada = s;
                      });
                    },
                    child: const Text('Ver Detalle', style: TextStyle(color: AppTheme.rojo, fontWeight: FontWeight.bold)),
                  ),
                ),
              )
            ],
          );
        })
      ],
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.grisTexto, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  Widget _tableCell(String text, {bool isSelected = false}) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          text,
          style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildDetailPanel() {
    final s = _solicitudSeleccionada;
    if (s == null) return const SizedBox();

    return Column(
      children: [
        // Detalle Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppTheme.grisOscuro,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.clienteNombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text('Expediente: ${s.numeroExpediente}', style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _solicitudSeleccionada = null;
                  });
                },
              )
            ],
          ),
        ),

        // Scrollable detail body
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 1. Semáforo SBS e info
              _buildSectionTitle('Estado del Cliente'),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.grisOscuro,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: s.calificacionSbs == 'Normal'
                            ? Colors.green
                            : (s.calificacionSbs == 'CPP' ? Colors.orange : Colors.red),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SBS: Calificación ${s.calificacionSbs}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text('DNI: ${s.clienteDni}', style: const TextStyle(color: AppTheme.grisTexto)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. Propuesta comercial
              _buildSectionTitle('Detalles del Crédito'),
              _detailRow('Monto Solicitado', 'S/. ${s.montoSolicitado.toStringAsFixed(2)}', highlightValue: true),
              _detailRow('Plazo Solicitado', '${s.plazoMeses} meses'),
              _detailRow('TEA Referencial', '${s.teaReferencial.toStringAsFixed(2)}%'),
              _detailRow('Cuota Estimada', 'S/. ${s.cuotaEstimada.toStringAsFixed(2)}'),
              _detailRow('Destino del Crédito', s.destinoCredito),
              const SizedBox(height: 20),

              // 3. Si la solicitud fue Aprobada o Desembolsada, mostrar campos definitivos del comité
              if (s.estado == 'aprobado' || s.estado == 'desembolsado') ...[
                _buildSectionTitle('Resolución del Comité'),
                _detailRow('Monto Aprobado', 'S/. ${(s.montoAprobado ?? s.montoSolicitado).toStringAsFixed(2)}', highlightValue: true),
                _detailRow('Cuota Definitiva', 'S/. ${(s.cuotaDefinitiva ?? s.cuotaEstimada).toStringAsFixed(2)}'),
                _detailRow('Día de Pago Pactado', 'Día ${s.diaPago ?? 30} de cada mes'),
                _detailRow(
                  'Fecha de Desembolso', 
                  s.fechaDesembolso != null 
                      ? '${s.fechaDesembolso!.day.toString().padLeft(2, '0')}/${s.fechaDesembolso!.month.toString().padLeft(2, '0')}/${s.fechaDesembolso!.year}'
                      : 'No establecida',
                ),
                _detailRow('Comentarios/Motivo', s.comentarioComite ?? 'Aprobado sin observaciones'),
                const SizedBox(height: 20),
                
                // Mostrar Cronograma Definitivo
                _buildSectionTitle('Cronograma de Amortización Definitivo'),
                _buildCronogramaEstatico(s),
                const SizedBox(height: 20),
              ],

              if (s.estado == 'rechazado') ...[
                _buildSectionTitle('Detalles de Rechazo'),
                _detailRow('Motivo de Rechazo', s.motivoRechazo ?? 'No especificado', highlightValue: true),
                const SizedBox(height: 20),
              ],

              // 4. Info del Negocio
              _buildSectionTitle('Información del Negocio'),
              _detailRow('Razón/Nombre', s.nombreNegocio),
              _detailRow('Giro o Rubro', s.tipoNegocio),
              _detailRow('Ingresos Estimados', 'S/. ${s.ingresosEstimados.toStringAsFixed(2)}'),
              _detailRow('Gastos Mensuales', 'S/. ${s.gastosMensuales.toStringAsFixed(2)}'),
              const SizedBox(height: 20),

              // 5. Buró de Crédito
              _buildSectionTitle('Resultado Buró (Sentinel/Equifax)'),
              if (s.buro != null) ...[
                if (_buroEnListaNegra(s.buro)) _buildAlertaRestriccionSbs(),
                _detailRow('Calificación SBS', s.buro!['calificacion_sbs'] ?? 'No registrada', highlightValue: true),
                _detailRow('Mayor Deuda Activa', 'S/. ${(s.buro!['mayor_deuda'] as num?)?.toDouble().toStringAsFixed(2) ?? "0.00"}'),
                _detailRow('Deuda Total SBS', 'S/. ${(s.buro!['deuda_total_pen'] as num?)?.toDouble().toStringAsFixed(2) ?? "0.00"}'),
                _detailRow('Días Máximos Mora', '${s.buro!['dias_mayor_mora'] ?? 0} días'),
              ] else ...[
                const Text(
                  'El operador no ha adjuntado consulta de buró todavía.',
                  style: TextStyle(color: AppTheme.grisTexto, fontStyle: FontStyle.italic, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),

              // 6. Firma Digital
              _buildSectionTitle('Firma Digital del Cliente'),
              if (s.firmaDigitalUrl != null && s.firmaDigitalUrl!.isNotEmpty) ...[
                Container(
                  height: 120,
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Builder(
                      builder: (context) {
                        try {
                          if (s.firmaDigitalUrl!.startsWith('firma_capturada_')) {
                            return Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.verified, color: Colors.green, size: 24),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Firma Capturada Electrónicamente - Movil (${s.clienteNombre})',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          final cleanBase64 = s.firmaDigitalUrl!.startsWith('data:image')
                              ? s.firmaDigitalUrl!.split(',').last
                              : s.firmaDigitalUrl!;
                          final bytes = base64Decode(cleanBase64.trim());
                          return Image.memory(
                            bytes,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => const Center(
                              child: Text('[Firma no renderizable]', style: TextStyle(color: Colors.black38)),
                            ),
                          );
                        } catch (e) {
                          return const Center(
                            child: Text('[Firma con formato inválido]', style: TextStyle(color: Colors.black38)),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ] else ...[
                const Text(
                  'Sin firma digital (Paso 4 incompleto o guardado como borrador).',
                  style: TextStyle(color: AppTheme.grisTexto, fontStyle: FontStyle.italic, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),

              // 7. Documentos (Previsualizador de imágenes integrado)
              _buildSectionTitle('Documentos del Expediente (${s.documentos.length})'),
              if (s.documentos.isNotEmpty)
                ...s.documentos.map((doc) => _buildDocumentPreview(doc))
              else ...[
                const Text(
                  'No se han subido documentos a esta solicitud.',
                  style: TextStyle(color: AppTheme.grisTexto, fontStyle: FontStyle.italic, fontSize: 13),
                ),
              ],
            ],
          ),
        ),

        // Decision Actions Panel
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppTheme.grisOscuro,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
          ),
          child: Column(
            children: [
              if (s.estado == 'recibido_comite') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _actualizarEstadoSolicitud(s.id, 'en_evaluacion'),
                        child: const Text('Iniciar Evaluación', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (s.estado == 'en_evaluacion') ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          foregroundColor: Colors.red,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _mostrarDialogoRechazo(s),
                        child: const Text('Rechazar Solicitud', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _mostrarDialogoAprobacion(s),
                        child: const Text('Aprobar Solicitud', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
              if (s.estado == 'aprobado') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _desembolsarSolicitud(s),
                        child: const Text('Desembolsar Fondos', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
              if (s.estado == 'desembolsado') ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
                  ),
                  child: const Center(
                    child: Text(
                      'Crédito ya Desembolsado y Activo',
                      style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
              if (s.estado == 'rechazado') ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: const Center(
                    child: Text(
                      'Esta solicitud fue Rechazada',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
              if (s.estado == 'borrador') ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: const Center(
                    child: Text(
                      'Borrador - Esperando envío del operador',
                      style: TextStyle(color: AppTheme.grisTexto, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentPreview(Map<String, dynamic> doc) {
    final url = doc['storage_url'] as String? ?? '';
    Widget imageWidget;
    if (url.startsWith('data:image') || !url.startsWith('http')) {
      try {
        final cleanBase64 = url.startsWith('data:image') ? url.split(',').last : url;
        final bytes = base64Decode(cleanBase64.trim());
        imageWidget = Image.memory(bytes, fit: BoxFit.cover);
      } catch (e) {
        imageWidget = const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text('Archivo no visualizable (Base64 inválido)', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        );
      }
    } else {
      imageWidget = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text('Error al descargar archivo remoto', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    return Card(
      color: AppTheme.grisOscuro,
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        collapsedBackgroundColor: Colors.white.withValues(alpha: 0.02),
        backgroundColor: Colors.white.withValues(alpha: 0.04),
        leading: const Icon(Icons.image, color: AppTheme.rojo),
        title: Text(
          _formatearTipoDoc(doc['tipo_documento'] ?? ''),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Text('Tamaño: ${doc['tamanio_kb'] ?? 0} KB', style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12)),
        children: [
          Container(
            height: 300,
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
                      decoration: BoxDecoration(
                        color: AppTheme.grisMedio,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatearTipoDoc(doc['tipo_documento'] ?? ''),
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: InteractiveViewer(
                              panEnabled: true,
                              boundaryMargin: const EdgeInsets.all(20),
                              minScale: 0.5,
                              maxScale: 4.0,
                              child: imageWidget,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              child: MouseRegion(
                cursor: SystemMouseCursors.zoomIn,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageWidget,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCronogramaEstatico(SolicitudAdminDetalle s) {
    final monto = s.montoAprobado ?? s.montoSolicitado;
    final dia = s.diaPago ?? 30;
    final fDes = s.fechaDesembolso ?? s.createdAt;
    
    final cuotasList = _calcularAmortizacion(
      principal: monto,
      teaPercent: s.teaReferencial,
      meses: s.plazoMeses,
      diaPago: dia,
      fechaDesembolso: fDes,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.grisOscuro,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1),
          1: FlexColumnWidth(2),
          2: FlexColumnWidth(2),
          3: FlexColumnWidth(2),
          4: FlexColumnWidth(2),
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Colors.white12),
            children: [
              _cellCron('N°', bold: true),
              _cellCron('Fec. Venc.', bold: true),
              _cellCron('Capital', bold: true),
              _cellCron('Interés', bold: true),
              _cellCron('Cuota', bold: true),
            ],
          ),
          ...cuotasList.map((c) => TableRow(
                children: [
                  _cellCron('${c['numero']}'),
                  _cellCron('${c['fecha']}'),
                  _cellCron('S/. ${(c['capital'] as double).toStringAsFixed(2)}'),
                  _cellCron('S/. ${(c['interes'] as double).toStringAsFixed(2)}'),
                  _cellCron('S/. ${(c['cuota'] as double).toStringAsFixed(2)}'),
                ],
              ))
        ],
      ),
    );
  }

  Widget _cellCron(String text, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: bold ? Colors.white : Colors.white70,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          fontSize: 11,
        ),
      ),
    );
  }

  // DIÁLOGOS Y ACCIONES DE DECISIÓN

  void _mostrarDialogoAprobacion(SolicitudAdminDetalle s) {
    final double defaultMonto = s.montoSolicitado;
    final int defaultDiaPago = 15;
    final DateTime defaultFechaDes = DateTime.now();

    final TextEditingController montoController = TextEditingController(text: defaultMonto.toStringAsFixed(0));
    final TextEditingController justificacionController = TextEditingController();
    int diaPago = defaultDiaPago;
    DateTime fechaDes = defaultFechaDes;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: AppTheme.grisMedio,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 1000,
            padding: const EdgeInsets.all(24),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                final double currentMonto = double.tryParse(montoController.text) ?? 0.0;
                final listCuotas = _calcularAmortizacion(
                  principal: currentMonto,
                  teaPercent: s.teaReferencial,
                  meses: s.plazoMeses,
                  diaPago: diaPago,
                  fechaDesembolso: fechaDes,
                );
                
                final double finalCuota = listCuotas.isNotEmpty ? listCuotas.first['cuota'] : 0.0;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Columna Izquierda: Formulario
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Resolución del Comité: Aprobar Crédito',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cliente: ${s.clienteNombre} | Expediente: ${s.numeroExpediente}',
                            style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                          ),
                          const SizedBox(height: 24),

                          // Campo Monto Aprobado
                          const Text('Monto Aprobado (S/.)', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: montoController,
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              setDialogState(() {});
                            },
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.grisOscuro,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.white10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppTheme.rojo),
                              ),
                              errorText: (currentMonto <= 0 || currentMonto > s.montoSolicitado)
                                  ? 'El monto debe ser mayor a 0 y menor o igual a S/. ${s.montoSolicitado.toStringAsFixed(0)}'
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Fila: Día de pago y Fecha Desembolso
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Día de Pago Mensual', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: AppTheme.grisOscuro,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.white10),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<int>(
                                          value: diaPago,
                                          dropdownColor: AppTheme.grisOscuro,
                                          style: const TextStyle(color: Colors.white),
                                          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                                          onChanged: (val) {
                                            if (val != null) {
                                              setDialogState(() => diaPago = val);
                                            }
                                          },
                                          items: List.generate(28, (i) => i + 1).map((day) => DropdownMenuItem(
                                                value: day,
                                                child: Text('Día $day de cada mes'),
                                              )).toList(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Fecha de Desembolso', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.grisOscuro,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(double.infinity, 45),
                                        side: const BorderSide(color: Colors.white10),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate: fechaDes,
                                          firstDate: DateTime(2020),
                                          lastDate: DateTime(2030),
                                          builder: (context, child) {
                                            return Theme(
                                              data: Theme.of(context).copyWith(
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
                                        if (picked != null) {
                                          setDialogState(() => fechaDes = picked);
                                        }
                                      },
                                      child: Text(
                                        '${fechaDes.day.toString().padLeft(2, '0')}/${fechaDes.month.toString().padLeft(2, '0')}/${fechaDes.year}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Campo Justificación del Comité
                          const Text('Comentario o Justificación del Comité', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: justificacionController,
                            style: const TextStyle(color: Colors.white),
                            maxLines: 3,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppTheme.grisOscuro,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.white10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppTheme.rojo),
                              ),
                              hintText: currentMonto < s.montoSolicitado
                                  ? 'Explicar por qué se aprueba un monto menor...'
                                  : 'Comentarios de aprobación...',
                              hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Botones de acción del diálogo
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                ),
                                onPressed: (currentMonto <= 0 || currentMonto > s.montoSolicitado)
                                    ? null
                                    : () async {
                                        final comment = justificacionController.text.trim();
                                        Navigator.pop(context);
                                        
                                        final exito = await _viewModel.aprobarSolicitud(
                                          solicitudId: s.id,
                                          montoAprobado: currentMonto,
                                          comentarioComite: comment.isNotEmpty ? comment : 'Aprobado por Comité',
                                          diaPago: diaPago,
                                          fechaDesembolso: fechaDes,
                                          cuotaDefinitiva: finalCuota,
                                        );

                                        if (exito) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Crédito Aprobado por el Comité con éxito.'),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(_viewModel.errorMensaje ?? 'Error al aprobar crédito'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                child: const Text('Confirmar Aprobación', style: TextStyle(fontWeight: FontWeight.bold)),
                              )
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(width: 24),
                    const VerticalDivider(color: Colors.white10),
                    const SizedBox(width: 24),

                    // Columna Derecha: Simulación del Cronograma
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Simulador de Amortización',
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'TEA: ${s.teaReferencial.toStringAsFixed(2)}%',
                                style: const TextStyle(color: AppTheme.rojo, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Generando cronograma con sistema francés según los valores actuales:',
                            style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                          ),
                          const SizedBox(height: 16),

                          // Vista de cronograma calculado dinámicamente
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.grisOscuro,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: listCuotas.isEmpty
                                  ? const Center(child: Text('Ingrese un monto válido', style: TextStyle(color: AppTheme.grisTexto)))
                                  : ListView(
                                      children: [
                                        Table(
                                          columnWidths: const {
                                            0: FlexColumnWidth(1),
                                            1: FlexColumnWidth(2),
                                            2: FlexColumnWidth(2),
                                            3: FlexColumnWidth(2),
                                            4: FlexColumnWidth(2),
                                          },
                                          children: [
                                            TableRow(
                                              decoration: const BoxDecoration(color: Colors.white12),
                                              children: [
                                                _cellCron('N°', bold: true),
                                                _cellCron('Fec. Venc.', bold: true),
                                                _cellCron('Capital', bold: true),
                                                _cellCron('Interés', bold: true),
                                                _cellCron('Cuota', bold: true),
                                              ],
                                            ),
                                            ...listCuotas.map((c) => TableRow(
                                                  children: [
                                                    _cellCron('${c['numero']}'),
                                                    _cellCron('${c['fecha']}'),
                                                    _cellCron('S/. ${(c['capital'] as double).toStringAsFixed(2)}'),
                                                    _cellCron('S/. ${(c['interes'] as double).toStringAsFixed(2)}'),
                                                    _cellCron('S/. ${(c['cuota'] as double).toStringAsFixed(2)}'),
                                                  ],
                                                ))
                                          ],
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.rojo.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.rojo.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Cuota Mensual Fija Est.:', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                Text(
                                  'S/. ${finalCuota.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _mostrarDialogoRechazo(SolicitudAdminDetalle s) {
    final TextEditingController motivoController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.grisMedio,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Rechazar Solicitud de Crédito', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Expediente: ${s.numeroExpediente} | Cliente: ${s.clienteNombre}', style: const TextStyle(color: AppTheme.grisTexto, fontSize: 12)),
              const SizedBox(height: 20),
              const Text('Motivo del Rechazo', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(
                controller: motivoController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.grisOscuro,
                  hintText: 'Describa el motivo por el cual el comité rechaza la solicitud...',
                  hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.white10)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.rojo)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final motivo = motivoController.text.trim();
                if (motivo.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor ingrese el motivo del rechazo'), backgroundColor: Colors.red),
                  );
                  return;
                }
                Navigator.pop(context);
                
                final exito = await _viewModel.rechazarSolicitud(
                  solicitudId: s.id,
                  motivoRechazo: motivo,
                );

                if (exito) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Solicitud Rechazada con éxito.'), backgroundColor: Colors.red),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(_viewModel.errorMensaje ?? 'Error al rechazar solicitud'), backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Confirmar Rechazo', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _desembolsarSolicitud(SolicitudAdminDetalle s) async {
    final hoy = DateTime.now();
    final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
    
    if (s.fechaDesembolso != null) {
      final fechaDes = s.fechaDesembolso!;
      final fechaDesSinHora = DateTime(fechaDes.year, fechaDes.month, fechaDes.day);
      
      if (fechaDesSinHora.isAfter(hoySinHora)) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.grisMedio,
            title: const Row(
              children: [
                Icon(Icons.warning, color: Colors.orange),
                SizedBox(width: 8),
                Text('Fecha Futura', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Text(
              'No es posible desembolsar hoy porque la fecha de desembolso programada (${fechaDes.day}/${fechaDes.month}/${fechaDes.year}) es futura.\n\nPor favor, espere a la fecha indicada o modifique la fecha de desembolso en la aprobación.',
              style: const TextStyle(color: AppTheme.grisTexto),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Entendido', style: TextStyle(color: AppTheme.rojo)),
              ),
            ],
          ),
        );
        return;
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppTheme.rojo)),
    );

    final exito = await _viewModel.desembolsarSolicitud(s);
    if (!mounted) return;
    Navigator.pop(context); // Cerrar barra de carga

    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Crédito Desembolsado y Activo en Cartera Vigente!'),
          backgroundColor: Colors.purple,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMensaje ?? 'Error al desembolsar fondos'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<Map<String, dynamic>> _calcularAmortizacion({
    required double principal,
    required double teaPercent,
    required int meses,
    required int diaPago,
    required DateTime fechaDesembolso,
  }) {
    final List<Map<String, dynamic>> cronograma = [];
    if (principal <= 0 || teaPercent <= 0 || meses <= 0) return cronograma;

    final double tea = teaPercent / 100.0;
    // Tasa Efectiva Mensual (TEM)
    final double tem = pow(1.0 + tea, 1.0 / 12.0) - 1.0;

    // Cuota mensual fija (Fórmula Francesa)
    final double cuota = principal * (tem * pow(1.0 + tem, meses)) / (pow(1.0 + tem, meses) - 1.0);

    double saldo = principal;
    DateTime fechaVencimiento = DateTime(fechaDesembolso.year, fechaDesembolso.month, diaPago);
    // Si la primera cuota vence antes del desembolso + 15 días, pasar al siguiente mes
    if (fechaVencimiento.isBefore(fechaDesembolso.add(const Duration(days: 15)))) {
      fechaVencimiento = DateTime(fechaVencimiento.year, fechaVencimiento.month + 1, diaPago);
    }

    for (int i = 1; i <= meses; i++) {
      final double interes = saldo * tem;
      double capital = cuota - interes;

      if (i == meses) {
        capital = saldo; // Ajustar la última cuota para liquidar exactamente el capital restante
      }

      final double cuotaTotal = capital + interes;
      saldo -= capital;

      cronograma.add({
        'numero': i,
        'fecha': '${fechaVencimiento.day.toString().padLeft(2, '0')}/${fechaVencimiento.month.toString().padLeft(2, '0')}/${fechaVencimiento.year}',
        'capital': capital,
        'interes': interes,
        'cuota': cuotaTotal,
        'saldo': max(0.0, saldo),
      });

      // Avanzar un mes
      fechaVencimiento = DateTime(fechaVencimiento.year, fechaVencimiento.month + 1, diaPago);
    }

    return cronograma;
  }

  bool _buroEnListaNegra(Map<String, dynamic>? buro) {
    if (buro == null) return false;
    final resultado = buro['resultado_json'];
    if (resultado is Map) {
      return resultado['en_lista_negra'] == true;
    }
    return false;
  }

  Widget _buildAlertaRestriccionSbs() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade400),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LISTA NEGRA — RESTRICCIÓN SBS',
            style: TextStyle(
              color: Color(0xFFFF5252),
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.4,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Cliente registrado en lista de inhabilitados de la SBS. '
            'Evaluar con máxima cautela; la decisión de aprobar o rechazar corresponde al comité.',
            style: TextStyle(
              color: Color(0xFFFFAB40),
              fontWeight: FontWeight.w600,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 12.0),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool highlightValue = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.grisTexto, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: highlightValue ? AppTheme.rojo : Colors.white,
                fontSize: 13,
                fontWeight: highlightValue ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatearTipoDoc(String tipo) {
    switch (tipo) {
      case 'dni_anverso':
        return 'DNI Anverso';
      case 'dni_reverso':
        return 'DNI Reverso';
      case 'foto_negocio':
        return 'Foto del Local/Negocio';
      case 'foto_visita':
        return 'Foto de la Visita de Campo';
      case 'ruc':
        return 'Ficha RUC';
      case 'recibo_servicios':
        return 'Recibo de Servicios';
      default:
        return tipo.toUpperCase();
    }
  }

  void _actualizarEstadoSolicitud(String id, String nuevoEstado) async {
    final exito = await _viewModel.cambiarEstado(id, nuevoEstado);
    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estado actualizado con éxito a ${_textoEstado(nuevoEstado)}'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMensaje ?? 'Error al actualizar estado'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
