import 'package:flutter/material.dart';
import '../view/auth/login_oficial_screen.dart';
import '../view/home/cartera_diaria_screen.dart';
import '../view/home/ficha_cliente_screen.dart';
import '../view/home/preevaluacion_screen.dart';
import '../view/home/solicitud_screen.dart';




class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    '/': (context) => const LoginOficialScreen(),
    '/cartera': (context) => const CarteraDiariaScreen(),
    '/preevaluacion': (context) => const PreEvaluacionScreen(),
    '/solicitud': (context) => const SolicitudScreen(),
    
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
      default:
        return MaterialPageRoute(
          builder: (context) => const LoginOficialScreen(),
        );
      }
    }
  }