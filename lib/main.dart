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

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Caja Huancayo - Ventas',
      theme: AppTheme.theme,
      initialRoute: '/',
      routes: AppRouter.routes,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}