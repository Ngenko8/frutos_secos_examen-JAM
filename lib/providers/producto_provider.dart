import 'package:flutter/material.dart';
import 'package:frutos_secos/models/producto.dart';
import 'package:frutos_secos/services/productos_service.dart';

class ProductosProvider with ChangeNotifier {
  List<Producto> _productos = [];
  bool isLoading = false;
  String? errorMessage;

  List<Producto> get productos => _productos;

  Future<void> cargarProductos() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _productos = await ProductosService.listar();
    } catch (e) {
      errorMessage = 'No fue posible cargar productos';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> agregarProducto(Producto p) async {
    try {
      await ProductosService.agregar(p);
      await cargarProductos();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible agregar el producto';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editarProducto(Producto p) async {
    try {
      await ProductosService.editar(p);
      await cargarProductos();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible editar el producto';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarProducto(int id) async {
    try {
      await ProductosService.eliminar(id);
      _productos.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible eliminar el producto';
      notifyListeners();
      return false;
    }
  }

  List<Producto> buscarProducto(String texto) {
    return _productos
        .where(
          (p) =>
              p.nombre.toLowerCase().contains(texto.toLowerCase()) ||
              p.categoria.toLowerCase().contains(texto.toLowerCase()),
        )
        .toList();
  }

  List<Producto> filtrarPorCategoria(String categoria) {
    if (categoria == 'Todas') return _productos;
    return _productos
        .where((p) => p.categoria.toLowerCase() == categoria.toLowerCase())
        .toList();
  }
}
