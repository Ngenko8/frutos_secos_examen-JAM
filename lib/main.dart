import 'package:flutter/material.dart';
import 'package:frutos_secos/screens/screen.dart';
import 'package:frutos_secos/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:frutos_secos/providers/producto_provider.dart';
import 'package:frutos_secos/providers/categoria_provider.dart';
import 'package:frutos_secos/providers/proveedor_provider.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductosProvider()),
        ChangeNotifierProvider(create: (_) => CategoriaProvider()),
        ChangeNotifierProvider(create: (_) => ProveedorProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Frutos Secos App',
        theme: AppTheme.lightTheme,
        initialRoute: '/login',
        routes: AppScreens.routes,
      ),
    );
  }
}
