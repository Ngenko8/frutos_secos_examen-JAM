import 'package:flutter/material.dart';
import 'package:frutos_secos/models/categoria.dart';
import 'package:frutos_secos/services/categorias_service.dart';

class CategoriaProvider extends ChangeNotifier {
  List<Categoria> _categorias = const [];
  bool isLoading = false;
  String? errorMessage;

  List<String> get categorias => ['Todas', ..._categorias.map((c) => c.nombre)];
  List<Categoria> get categoriasRaw => _categorias;

  Future<void> cargar() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _categorias = await CategoriasService.listar();
    } catch (e) {
      errorMessage = 'No fue posible cargar categorías';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> agregar(Categoria c) async {
    try {
      await CategoriasService.agregar(c);
      await cargar();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible agregar la categoría';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editar(Categoria c) async {
    try {
      await CategoriasService.editar(c);
      await cargar();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible editar la categoría';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await CategoriasService.eliminar(id);
      _categorias.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible eliminar la categoría';
      notifyListeners();
      return false;
    }
  }
}
