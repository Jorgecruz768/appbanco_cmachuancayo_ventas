import 'package:flutter/material.dart';
import '../../viewmodel/auth_oficial_viewmodel.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/caja_huancayo_logo.dart';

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
      final perfil = await _viewModel.obtenerPerfilUsuario();
      if (!mounted) return;
      if (perfil == 'administrador') {
        Navigator.pushReplacementNamed(context, '/admin_web');
      } else {
        Navigator.pushReplacementNamed(context, '/cartera');
      }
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 900) {
            return Row(
              children: [
                // Left Panel - branding
                Expanded(
                  child: Container(
                    color: AppTheme.rojo,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CajaHuancayoLogo(
                            variant: CajaHuancayoLogoVariant.full,
                            tone: CajaHuancayoLogoTone.onRed,
                            height: 72,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Portal Oficial de Crédito y Decisiones',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Right Panel - Login Card
                Container(
                  width: 500,
                  color: AppTheme.grisOscuro,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Iniciar Sesión',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.blanco,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Ingresa tu código de empleado oficial para continuar.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.grisTexto,
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Inputs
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
                          const SizedBox(height: 20),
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
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _intentarLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.rojo,
                                foregroundColor: AppTheme.blanco,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Ingresar al Portal',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Credenciales de prueba
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.grisMedio,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Credenciales de prueba:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.grisTexto,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Asesor: OC-2024-081 | clave: caja2024',
                                  style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Comité (Admin): AD-2024-001 | clave: caja2024',
                                  style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            // Mobile view (Original view)
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        const CajaHuancayoLogo(
                          variant: CajaHuancayoLogoVariant.full,
                          tone: CajaHuancayoLogoTone.onDark,
                          height: 64,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Portal Oficial de Crédito',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.grisTexto,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 50),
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
                        Container(
                          width: double.infinity,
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
                              SizedBox(height: 4),
                              Text(
                                'Asesor: OC-2024-081 | clave: caja2024',
                                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
                              ),
                              Text(
                                'Comité (Admin): AD-2024-001 | clave: caja2024',
                                style: TextStyle(color: AppTheme.grisTexto, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}