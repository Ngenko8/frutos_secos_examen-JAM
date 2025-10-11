import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:frutos_secos/models/producto.dart';

class ProductosProvider with ChangeNotifier {
  final String _baseUrl = 'https://frutossecosapp-default-rtdb.firebaseio.com/productos.json';

  List<Producto> _productos = [];
  bool isLoading = false;
  String? errorMessage;

  List<Producto> get productos => _productos;

  Future<void> cargarProductos() async {
    isLoading = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse(_baseUrl));
      if (res.statusCode == 200) {
        final Map<String, dynamic>? data = json.decode(res.body);
        if (data != null) {
          _productos = data.entries.map((e) {
            final productoData = Map<String, dynamic>.from(e.value);
            return Producto(
              id: e.key,
              nombre: productoData['nombre'] ?? '',
              precio: double.tryParse(productoData['precio'].toString()) ?? 0,
              categoria: productoData['categoria'] ?? '',
              imagenUrl: productoData['imagenUrl'] ?? '',
            );
          }).toList();
        }
      } else {
        errorMessage = 'Error al cargar productos (${res.statusCode})';
      }
    } catch (e) {
      errorMessage = 'Error: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> agregarProducto(Producto nuevo) async {
    final res = await http.post(
      Uri.parse(_baseUrl),
      body: json.encode({
        'nombre': nuevo.nombre,
        'precio': nuevo.precio,
        'categoria': nuevo.categoria,
        'imagenUrl': nuevo.imagenUrl,
      }),
    );

    if (res.statusCode == 200) {
      final id = json.decode(res.body)['name'];
      _productos.add(Producto(
        id: id,
        nombre: nuevo.nombre,
        precio: nuevo.precio,
        categoria: nuevo.categoria,
        imagenUrl: nuevo.imagenUrl,
      ));
      notifyListeners();
    }
  }

  Future<void> actualizarProducto(Producto producto) async {
    final url =
        'https://frutossecosapp-default-rtdb.firebaseio.com/productos/${producto.id}.json';
    await http.patch(
      Uri.parse(url),
      body: json.encode({
        'nombre': producto.nombre,
        'precio': producto.precio,
        'categoria': producto.categoria,
        'imagenUrl': producto.imagenUrl,
      }),
    );
    final index = _productos.indexWhere((p) => p.id == producto.id);
    if (index >= 0) {
      _productos[index] = producto;
      notifyListeners();
    }
  }

  Future<void> eliminarProducto(String id) async {
    final url =
        'https://frutossecosapp-default-rtdb.firebaseio.com/productos/$id.json';
    await http.delete(Uri.parse(url));
    _productos.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  List<Producto> buscarProducto(String texto) {
    return _productos
        .where((p) =>
            p.nombre.toLowerCase().contains(texto.toLowerCase()) ||
            p.categoria.toLowerCase().contains(texto.toLowerCase()))
        .toList();
  }

  List<Producto> filtrarPorCategoria(String categoria) {
    if (categoria == 'Todas') return _productos;
    return _productos
        .where((p) => p.categoria.toLowerCase() == categoria.toLowerCase())
        .toList();
  }
}
