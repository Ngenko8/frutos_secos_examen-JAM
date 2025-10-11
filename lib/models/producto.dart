class Producto {
  final String id;
  final String nombre;
  final String categoria;
  final double precio;
  final String imagenUrl;

  Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.imagenUrl,
  });

  factory Producto.fromMap(Map<String, dynamic> data, String id) {
  return Producto(
    id: id,
    nombre: data['nombre'] ?? '',
    categoria: data['categoria'] ?? '',
    imagenUrl: data['imagen'] ?? data['imagenUrl'] ?? '',
    precio: (data['precio'] is int)
        ? (data['precio'] as int).toDouble()
        : (double.tryParse(data['precio'].toString()) ?? 0.0),
  );
}

}