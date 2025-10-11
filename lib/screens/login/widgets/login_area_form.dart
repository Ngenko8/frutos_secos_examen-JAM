import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginAreaForm extends StatefulWidget {
  const LoginAreaForm({super.key});

  @override
  State<LoginAreaForm> createState() => _LoginAreaFormState();
}

class _LoginAreaFormState extends State<LoginAreaForm> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  bool cargando = false;

  Future<void> _login() async {
    setState(() => cargando = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.message}')),
      );
    } finally {
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: emailCtrl,
          decoration: const InputDecoration(
            labelText: 'Correo electrónico',
            prefixIcon: Icon(Icons.mail_outline),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: passCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Contraseña',
            prefixIcon: Icon(Icons.lock_outline),
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: cargando ? null : _login,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.brown,
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: cargando
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Ingresar'),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/register'),
          child: const Text(
            '¿No tienes cuenta? Regístrate aquí',
            style: TextStyle(color: Colors.brown),
          ),
        ),
      ],
    );
  }
}
