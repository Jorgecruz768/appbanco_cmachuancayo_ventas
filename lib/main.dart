import 'package:flutter/material.dart';
import 'navigation/app_router.dart';
import 'ui/theme/app_theme.dart';

void main() {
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