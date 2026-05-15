import 'package:flutter/material.dart';

class AuthOficialViewModel extends ChangeNotifier {
  // --- Credenciales hardcodeadas ---
  final String _codigoCorrecto = 'OC-2024-081';
  final String _contrasenaCorrrecta = 'caja2024';

  // --- Estado ---
  bool isLoading = false;
  String? errorMensaje;

  bool login(String codigo, String contrasena) {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    Future.delayed(const Duration(seconds: 1), () {
      isLoading = false;
      notifyListeners();
    });

    if (codigo == _codigoCorrecto && contrasena == _contrasenaCorrrecta) {
      return true;
    } else {
      errorMensaje = 'Código o contraseña incorrectos';
      notifyListeners();
      return false;
    }
  }

  void limpiarError() {
    errorMensaje = null;
    notifyListeners();
  }
}