import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frutos_secos/models/producto.dart';

class ProductosService {
  static const String baseUrl =
      'https://frutossecosapp-default-rtdb.firebaseio.com/productos';

  static Future<List<Producto>> obtenerProductos() async {
    final url = Uri.parse('$baseUrl.json');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      List<Producto> productos = [];

      data.forEach((id, item) {
        productos.add(
          Producto(
            id: id,
            nombre: item['nombre'] ?? '',
            categoria: item['categoria'] ?? '',
            precio: (item['precio'] is int)
                ? (item['precio'] as int).toDouble()
                : double.tryParse(item['precio'].toString()) ?? 0.0,
            imagenUrl: item['imagen'] ?? '',
          ),
        );
      });

      return productos;
    } else {
      throw Exception('Error al obtener productos: ${response.statusCode}');
    }
  }

  static Future<void> agregarProducto(Producto producto) async {
    final url = Uri.parse('$baseUrl.json');

    final response = await http.post(
      url,
      body: json.encode({
        'nombre': producto.nombre,
        'categoria': producto.categoria,
        'precio': producto.precio,
        'imagen': producto.imagenUrl,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al agregar producto');
    }
  }

  static Future<void> editarProducto(Producto producto) async {
    if (producto.id.isEmpty) return;

    final url = Uri.parse('$baseUrl/${producto.id}.json');

    final response = await http.patch(
      url,
      body: json.encode({
        'nombre': producto.nombre,
        'categoria': producto.categoria,
        'precio': producto.precio,
        'imagen': producto.imagenUrl,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al editar producto');
    }
  }

  static Future<void> eliminarProducto(String id) async {
    final url = Uri.parse('$baseUrl/$id.json');
    final response = await http.delete(url);

    if (response.statusCode != 200) {
      throw Exception('Error al eliminar producto');
    }
  }
}
