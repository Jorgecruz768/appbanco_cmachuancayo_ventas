import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _keyMenuManoIzquierda = 'menu_mano_izquierda';

  /// `false` = menú a la derecha (predeterminado).
  /// `true` = menú a la izquierda, más cómodo con la mano izquierda.
  static Future<bool> menuParaManoIzquierda() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyMenuManoIzquierda) ?? false;
  }

  static Future<void> setMenuParaManoIzquierda(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMenuManoIzquierda, value);
  }
}
