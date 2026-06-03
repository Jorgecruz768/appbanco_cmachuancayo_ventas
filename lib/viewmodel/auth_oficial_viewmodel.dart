import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthOficialViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  bool isLoading = false;
  String? errorMensaje;

  Future<bool> login(String codigo, String contrasena) async {
    isLoading = true;
    errorMensaje = null;
    notifyListeners();

    try {
      // Email fijo del usuario en Supabase
      final email = 'oc20240081@cajahuancayo.com.pe';  // ← CAMBIADO

      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: contrasena,
      );

      if (response.user != null) {
        isLoading = false;
        notifyListeners();
        return true;
      } else {
        errorMensaje = 'Código o contraseña incorrectos';
        isLoading = false;
        notifyListeners();
        return false;
      }
    } on AuthException catch (_) {
      errorMensaje = 'Código o contraseña incorrectos';
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMensaje = 'Error de conexión. Verifica tu internet.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    notifyListeners();
  }

  void limpiarError() {
    errorMensaje = null;
    notifyListeners();
  }
}