import 'package:flutter/material.dart';

class CategoriaProvider extends ChangeNotifier {
  final List<String> _categorias = [
    'Todas',
    'Frutos secos',
    'Frutas deshidratadas',
    'Frutas saladas'
  ];

  List<String> get categorias => _categorias;
}
