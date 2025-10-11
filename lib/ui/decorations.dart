import 'package:flutter/material.dart';

BoxDecoration boxDecoracionPrecio({
  Color color = const Color.fromARGB(255, 255, 230, 200),
  double radio = 25,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.only(
      topRight: Radius.circular(radio),
      bottomLeft: Radius.circular(radio),
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.8),
        blurRadius: 6,
        offset: const Offset(2, 3),
      ),
    ],
  );
}
