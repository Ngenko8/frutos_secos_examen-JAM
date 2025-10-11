import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frutos_secos/theme/app_theme.dart';
import 'package:frutos_secos/ui/inputs_decorations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    final email = emailCtrl.text.trim();
    final password = passCtrl.text.trim();
    final confirm = confirmCtrl.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      _mostrarSnackBar('Por favor completa todos los campos.');
      return;
    }

    if (password != confirm) {
      _mostrarSnackBar('Las contraseñas no coinciden.');
      return;
    }

    if (password.length < 6) {
      _mostrarSnackBar('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      if (!mounted) return;
      _mostrarSnackBar('Cuenta creada exitosamente.');
      Navigator.pushReplacementNamed(context, '/login');
    } on FirebaseAuthException catch (e) {
      String mensaje = 'Error al crear cuenta.';
      if (e.code == 'email-already-in-use') {
        mensaje = 'El correo ya está registrado.';
      } else if (e.code == 'invalid-email') {
        mensaje = 'Correo electrónico inválido.';
      }
      _mostrarSnackBar(mensaje);
    } catch (e) {
      _mostrarSnackBar('Error inesperado: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _mostrarSnackBar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.primaryColor,
        content: Text(mensaje, textAlign: TextAlign.center),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Crear cuenta'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.spa_rounded,
                  size: 80, color: AppTheme.primaryColor),
              const SizedBox(height: 20),
              const Text(
                'Regístrate en Frutos Secos 🥜',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecorations.authInputDecoration(
                  hintText: 'Correo electrónico',
                  labelText: 'Correo electrónico',
                  prefixIcon: Icons.email_outlined,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: InputDecorations.authInputDecoration(
                  hintText: 'Contraseña',
                  labelText: 'Contraseña',
                  prefixIcon: Icons.lock_outline,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: InputDecorations.authInputDecoration(
                  hintText: 'Confirmar contraseña',
                  labelText: 'Confirmar contraseña',
                  prefixIcon: Icons.lock_person_outlined,
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Registrarse',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text(
                  '¿Ya tienes una cuenta? Inicia sesión',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
