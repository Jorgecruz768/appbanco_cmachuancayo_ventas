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
      // Mapeo dinámico de códigos a correos electrónicos de Supabase
      String email = '';
      final codigoLimpio = codigo.trim().toUpperCase();
      if (codigoLimpio == 'AD-2024-001') {
        email = 'admin@cajahuancayo.com.pe';
      } else if (codigoLimpio == 'OC-2024-081') {
        email = 'oc20240081@cajahuancayo.com.pe';
      } else {
        email = '${codigoLimpio.toLowerCase().replaceAll('-', '')}@cajahuancayo.com.pe';
      }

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

  Future<String?> obtenerPerfilUsuario() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('asesores_negocio')
          .select('perfil')
          .eq('user_id', user.id)
          .single();

      return response['perfil'] as String?;
    } catch (e) {
      return null;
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