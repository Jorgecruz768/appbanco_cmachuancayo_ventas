import 'package:flutter/material.dart';
import '../view/auth/login_oficial_screen.dart';
import '../view/home/cartera_diaria_screen.dart';
import '../view/home/ficha_cliente_screen.dart';
import '../view/home/preevaluacion_screen.dart';
import '../view/home/solicitud_screen.dart';
import '../view/home/buro_screen.dart';
import '../view/home/transmision_screen.dart';
import '../view/home/estado_solicitudes_screen.dart';
import '../view/home/cobranza_screen.dart';
import '../view/home/reportes_screen.dart';
import '../view/home/admin_web_screen.dart';

class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    '/': (context) => const LoginOficialScreen(),
    '/cartera': (context) => const CarteraDiariaScreen(),
    '/preevaluacion': (context) => const PreEvaluacionScreen(),
    '/solicitud': (context) => const SolicitudScreen(),
    '/buro': (context) => const BuroScreen(),  // ← para navegación sin parámetros
    '/mis_solicitudes': (context) => const EstadoSolicitudesScreen(),
    '/cobranza': (context) => const CobranzaScreen(),
    '/reportes': (context) => const ReportesScreen(),
    '/admin_web': (context) => const AdminWebScreen(),
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/ficha':
        final args = settings.arguments as Map<String, String>;
        return MaterialPageRoute(
          builder: (context) => FichaClienteScreen(
            clienteId: args['clienteId']!,
            nombreCliente: args['nombreCliente']!,
          ),
        );
      case '/transmision':
        final args = settings.arguments as Map<String, String>;
        return MaterialPageRoute(
          builder: (context) => TransmisionScreen(
            solicitudId: args['solicitudId']!,
            clienteNombre: args['clienteNombre']!,
          ),
        );
      case '/buro':  // ← AGREGAR
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          builder: (context) => BuroScreen(
            solicitudId: args?['solicitudId'],
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => const LoginOficialScreen(),
        );
    }
  }
}