import 'package:flutter/material.dart';
import 'package:frutos_secos/theme/app_theme.dart';

class ProveedorScreen extends StatelessWidget {
  const ProveedorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
      ),
      body: const Center(
        child: Text(
          'Pantalla de Proveedores en construcción...',
          style: TextStyle(fontSize: 18, color: AppTheme.textColor),
        ),
      ),
    );
  }
}
