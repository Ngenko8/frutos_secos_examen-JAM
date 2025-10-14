import 'package:flutter/material.dart';
import 'package:frutos_secos/models/proveedor.dart';
import 'package:frutos_secos/services/proveedores_service.dart';

class ProveedorProvider extends ChangeNotifier {
  List<Proveedor> _proveedores = const [];
  bool isLoading = false;
  String? errorMessage;

  List<Proveedor> get proveedores => _proveedores;

  Future<void> cargar() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _proveedores = await ProveedoresService.listar();
    } catch (e) {
      errorMessage = 'No fue posible cargar proveedores';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> agregar(Proveedor p) async {
    try {
      await ProveedoresService.agregar(p);
      await cargar();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible agregar el proveedor';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editar(Proveedor p) async {
    try {
      await ProveedoresService.editar(p);
      await cargar();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible editar el proveedor';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await ProveedoresService.eliminar(id);
      _proveedores.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (_) {
      errorMessage = 'No fue posible eliminar el proveedor';
      notifyListeners();
      return false;
    }
  }
}
