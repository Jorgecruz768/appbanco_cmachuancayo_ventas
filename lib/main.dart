import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'navigation/app_router.dart';
import 'ui/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ekyjnnbvonpldzssnhjc.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVreWpubmJ2b25wbGR6c3NuaGpjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA1MTQxMTgsImV4cCI6MjA5NjA5MDExOH0.YYY76Tnoseb6Fi_kRJISPiBZQY0Se5k9E21o_bkSCVA',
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
    );
  }
}