import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'navigation/app_router.dart';
import 'ui/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zjshfbpwbokbzkqbaohz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inpqc2hmYnB3Ym9rYnprcWJhb2h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA1MjI1MjgsImV4cCI6MjA5NjA5ODUyOH0.aqYHQXObNdNIpekNeZjFHoBARXAnx_MSM_HuZ80qT7g',
  );

  // Determinar la ruta inicial según si hay una sesión activa de Supabase y el rol del usuario
  final session = Supabase.instance.client.auth.currentSession;
  String initialRoute = '/';

  if (session != null) {
    try {
      final user = session.user;
      final response = await Supabase.instance.client
          .from('asesores_negocio')
          .select('perfil')
          .eq('user_id', user.id)
          .single();
      
      final perfil = response['perfil'] as String?;
      if (perfil == 'administrador') {
        initialRoute = '/admin_web';
      } else {
        initialRoute = '/cartera';
      }
    } catch (e) {
      initialRoute = '/';
    }
  }

  runApp(MainApp(initialRoute: initialRoute));
}

class MainApp extends StatelessWidget {
  final String initialRoute;
  const MainApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Caja Huancayo - Ventas',
      theme: AppTheme.theme,
      initialRoute: initialRoute,
      routes: AppRouter.routes,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}