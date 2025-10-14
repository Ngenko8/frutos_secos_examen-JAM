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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.message}')));
    } finally {
      setState(() => cargando = false);
    }
  }

  Future<void> _resetPassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var email = emailCtrl.text.trim();

    if (email.isEmpty) {
      final tmp = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Recuperar contraseña'),
          content: TextField(
            controller: tmp,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo electrónico'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, tmp.text.trim()),
              child: const Text('Enviar'),
            ),
          ],
        ),
      );
      if (result == null || result.isEmpty) return;
      email = result;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Te enviamos un correo para restablecer tu contraseña.',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'invalid-email':
          msg = 'El correo ingresado no es válido.';
          break;
        case 'user-not-found':
          msg = 'No existe un usuario con ese correo.';
          break;
        default:
          msg = 'No pudimos enviar el correo: ${e.code}';
      }
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error inesperado: $e')));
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
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _resetPassword(context),
          child: const Text(
            '¿Olvidaste tu contraseña? Recupérala aquí',
            style: TextStyle(color: Colors.brown),
          ),
        ),
      ],
    );
  }
}
