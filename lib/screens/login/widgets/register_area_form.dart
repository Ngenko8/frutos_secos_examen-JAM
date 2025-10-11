import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frutos_secos/providers/auth_provider.dart';
import '../../../ui/inputs_decorations.dart';

class RegisterAreaForm extends StatefulWidget {
  const RegisterAreaForm({super.key});

  @override
  State<RegisterAreaForm> createState() => _RegisterAreaFormState();
}

class _RegisterAreaFormState extends State<RegisterAreaForm> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Form(
      key: formKey,
      child: Column(
        children: [
          TextFormField(
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecorations.authInputDecoration(
              hintText: 'correo@ejemplo.com',
              labelText: 'Correo electrónico',
              prefixIcon: Icons.email_outlined,
            ),
            onChanged: (value) => email = value,
            validator: (value) {
              String pattern =
                  r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$';
              RegExp regex = RegExp(pattern);
              return regex.hasMatch(value ?? '')
                  ? null
                  : 'Ingrese un correo válido';
            },
          ),
          const SizedBox(height: 20),

          TextFormField(
            autocorrect: false,
            obscureText: true,
            decoration: InputDecorations.authInputDecoration(
              hintText: '******',
              labelText: 'Contraseña',
              prefixIcon: Icons.lock_outline,
            ),
            onChanged: (value) => password = value,
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Ingrese una contraseña';
              if (utf8.encode(value).length < 6) {
                return 'Debe tener al menos 6 caracteres';
              }
              return null;
            },
          ),
          const SizedBox(height: 30),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: authProvider.isLoading
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    if (!formKey.currentState!.validate()) return;

                    final registerOk = await authProvider.register(
                      email.trim(),
                      password.trim(),
                    );

                    if (!context.mounted) return;

                    if (registerOk) {
                      final snackBar = SnackBar(
                        content: const Text('Registro exitoso. Inicia sesión.'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);

                      Navigator.pushReplacementNamed(context, '/login');
                    } else {
                      final snackBar = SnackBar(
                        content: Text(
                          authProvider.errorMessage ??
                              'Error al registrar usuario',
                        ),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    }
                  },
            child: authProvider.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'Registrar',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
          ),

          const SizedBox(height: 20),

          TextButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
            child: const Text(
              '¿Ya tienes una cuenta? Inicia sesión aquí',
              style: TextStyle(color: Colors.brown, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
