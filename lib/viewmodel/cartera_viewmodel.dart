import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ClienteCartera {
  final String id;
  final String nombre;
  final String tipoGestion;
  final String estado;
  final String dni;
  final String distrito;
  final double monto;
  final String prioridad;
  final int scorePrioridad;

  ClienteCartera({
    required this.id,
    required this.nombre,
    required this.tipoGestion,
    required this.estado,
    required this.dni,
    required this.distrito,
    required this.monto,
    required this.prioridad,
    required this.scorePrioridad,
  });
}

class CarteraViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  String nombreOficial = '';
  String codigoOficial = '';
  final String fechaHoy =
      '${DateTime.now().day.toString().padLeft(2, '0')}/'
      '${DateTime.now().month.toString().padLeft(2, '0')}/'
      '${DateTime.now().year}';

  List<ClienteCartera> clientes = [];
  bool isLoading = false;
  String? errorMensaje;

  int get totalVisitas => clientes.length;
  int get visitados => clientes.where((c) => c.estado == 'visitado').length;
  int get pendientes => clientes.where((c) => c.estado == 'pendiente').length;

  Future<void> cargarDatos() async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      // Obtener usuario autenticado
      final user = _supabase.auth.currentUser;
      if (user == null) {
        errorMensaje = 'No hay sesión activa';
        isLoading = false;
        notifyListeners();
        return;
      }

      // Obtener datos del asesor
      final asesorResponse = await _supabase
          .from('asesores_negocio')
          .select()
          .eq('user_id', user.id)
          .single();

      nombreOficial =
          '${asesorResponse['nombres']} ${asesorResponse['apellidos']}';
      codigoOficial = asesorResponse['codigo_empleado'];

      // Obtener cartera del día
      final hoy = DateTime.now().toIso8601String().substring(0, 10);
      final carteraResponse = await _supabase
          .from('cartera_diaria')
          .select('''
            id,
            tipo_gestion,
            prioridad,
            score_prioridad,
            estado_visita,
            clientes (
              id,
              nombres,
              apellidos,
              numero_documento,
              direccion,
              ingresos_estimados
            )
          ''')
          .eq('asesor_id', asesorResponse['id'])
          .eq('fecha_asignacion', hoy)
          .order('score_prioridad', ascending: false);

      clientes = (carteraResponse as List).map((item) {
        final cliente = item['clientes'];
        final direccion = (cliente['direccion'] as String?) ?? '';
        final partes = direccion.split(',');
        final distrito = partes.length > 1 ? partes.last.trim() : direccion;

        return ClienteCartera(
          id: item['id'],
          nombre: '${cliente['nombres']} ${cliente['apellidos']}',
          tipoGestion: item['tipo_gestion'],
          estado: item['estado_visita'],
          dni: cliente['numero_documento'],
          distrito: distrito,
          monto: (cliente['ingresos_estimados'] as num?)?.toDouble() ?? 0.0,
          prioridad: item['prioridad'],
          scorePrioridad: item['score_prioridad'] ?? 0,
        );
      }).toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMensaje = 'Error al cargar la cartera: $e';
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> logout() async {
  await _supabase.auth.signOut();
  notifyListeners();
  }
}