import 'package:flutter/material.dart';
import 'package:frutos_secos/screens/login/widgets/login_area_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9EFEA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              SizedBox(height: 40),
              Icon(Icons.spa, color: Colors.brown, size: 60),
              SizedBox(height: 20),
              Text(
                'Bienvenido a Frutos Secos 🥜',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown,
                ),
              ),
              SizedBox(height: 40),
              LoginAreaForm(),
            ],
          ),
        ),
      ),
    );
  }
}
