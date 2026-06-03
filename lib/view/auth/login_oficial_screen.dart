import 'package:flutter/material.dart';
import '../../viewmodel/auth_oficial_viewmodel.dart';
import '../../ui/theme/app_theme.dart';

class LoginOficialScreen extends StatefulWidget {
  const LoginOficialScreen({super.key});

  @override
  State<LoginOficialScreen> createState() => _LoginOficialScreenState();
}

class _LoginOficialScreenState extends State<LoginOficialScreen> {
  final TextEditingController _codigo = TextEditingController();
  final TextEditingController _contrasena = TextEditingController();
  final AuthOficialViewModel _viewModel = AuthOficialViewModel();
  bool _verContrasena = false;

  @override
  void dispose() {
    _codigo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  // ✅ EL MÉTODO VA AQUÍ, DENTRO DE LA CLASE
  void _intentarLogin() async {
    setState(() {});

    final exito = await _viewModel.login(
      _codigo.text.trim(),
      _contrasena.text.trim(),
    );

     // 👇 Agrega esta línea para verificar que la pantalla sigue montada
    if (!mounted) return;
    
    if (exito) {
      Navigator.pushReplacementNamed(context, '/cartera');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMensaje ?? 'Error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grisOscuro,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // --- Logo ---
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.rojo,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.account_balance,
                  color: AppTheme.blanco,
                  size: 60,
                ),
              ),
              const SizedBox(height: 20),

              // --- Nombre entidad ---
              const Text(
                'Caja Huancayo',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.rojo,
                ),
              ),
              const Text(
                'Portal Oficial de Crédito',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.grisTexto,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 50),

              // --- Campo código de empleado ---
              TextField(
                controller: _codigo,
                style: const TextStyle(color: AppTheme.blanco),
                decoration: InputDecoration(
                  labelText: 'Código de Empleado',
                  labelStyle: const TextStyle(color: AppTheme.grisTexto),
                  prefixIcon: const Icon(Icons.badge, color: AppTheme.rojo),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.grisMedio),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.rojo, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.grisMedio,
                ),
              ),
              const SizedBox(height: 16),

              // --- Campo contraseña ---
              TextField(
                controller: _contrasena,
                obscureText: !_verContrasena,
                style: const TextStyle(color: AppTheme.blanco),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  labelStyle: const TextStyle(color: AppTheme.grisTexto),
                  prefixIcon: const Icon(Icons.lock, color: AppTheme.rojo),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _verContrasena ? Icons.visibility : Icons.visibility_off,
                      color: AppTheme.rojo,
                    ),
                    onPressed: () {
                      setState(() => _verContrasena = !_verContrasena);
                    },
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.grisMedio),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.rojo, width: 2),
                  ),
                  filled: true,
                  fillColor: AppTheme.grisMedio,
                ),
              ),
              const SizedBox(height: 30),

              // --- Botón ingresar ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _intentarLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.rojo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Ingresar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.blanco,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Credenciales de prueba ---
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.grisMedio,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Text(
                      'Credenciales de prueba:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.grisTexto,
                      ),
                    ),
                    Text(
                      'Código: OC-2024-081',
                      style: TextStyle(color: AppTheme.grisTexto),
                    ),
                    Text(
                      'Contraseña: caja2024',
                      style: TextStyle(color: AppTheme.grisTexto),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}