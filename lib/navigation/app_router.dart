import 'package:flutter/material.dart';
import '../view/auth/login_oficial_screen.dart';
import '../view/home/cartera_diaria_screen.dart';

class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    '/': (context) => const LoginOficialScreen(),
    '/cartera': (context) => const CarteraDiariaScreen(),
  };
}