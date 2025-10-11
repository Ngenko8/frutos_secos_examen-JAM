import 'package:frutos_secos/screens/login/login_screen.dart';
import 'package:frutos_secos/screens/register/register_screen.dart';
import 'package:frutos_secos/screens/home/home_screen.dart';
import 'package:frutos_secos/screens/categoria/categoria_screen.dart';
import 'package:frutos_secos/screens/proveedor/proveedor_screen.dart';
import 'package:frutos_secos/screens/productos/productos_screen.dart';

class AppScreens {
  static final routes = {
    '/login': (_) => const LoginScreen(),
    '/register': (_) => const RegisterScreen(),
    '/home': (_) => const HomeScreen(),
    '/productos': (_) => const ProductosScreen(),
    '/categorias': (_) => const CategoriaScreen(),
    '/proveedores': (_) => const ProveedorScreen(),
  };
}
