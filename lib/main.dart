import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manajemen Sewa',
      debugShowCheckedModeBanner: false, 
      
      // memanggil tema Hitam Putih Abu
      theme: AppTheme.lightTheme, 
      
      // mengarahkan tampilan awal langsung ke LoginScreen yang sesungguhnya
      home: const LoginScreen(),
    );
  }
}