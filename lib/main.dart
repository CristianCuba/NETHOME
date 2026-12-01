import 'package:flutter/material.dart';
import 'screens/inicio_red_screen.dart';

void main() {
  runApp(const NetHomeApp());
}

class NetHomeApp extends StatelessWidget {
  const NetHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NETHOME',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const InicioRedScreen(),
    );
  }
}