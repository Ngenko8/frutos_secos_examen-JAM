import 'package:flutter/material.dart';

class ProveedorProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> proveedores = [
    {'id': '1', 'nombre': 'Distribuidora Los Andes', 'contacto': 'contacto@losandes.cl'},
    {'id': '2', 'nombre': 'Frutos del Norte', 'contacto': 'ventas@frutosnorte.cl'},
    {'id': '3', 'nombre': 'Secos Premium Ltda.', 'contacto': 'contacto@secospremium.cl'},
  ];

  List<Map<String, dynamic>> getProveedores() => proveedores;
}
