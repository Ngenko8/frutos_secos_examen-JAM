class Producto {
  final int id;
  final String nombre;
  final String categoria;
  final double precio;
  final String imagenUrl;
  final String estado;

  const Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.imagenUrl,
    this.estado = 'Activo',
  });

  factory Producto.fromJson(Map<String, dynamic> j) {
    final id = int.tryParse('${j['product_id'] ?? j['id'] ?? 0}') ?? 0;
    final nombre =
        j['product_name']?.toString() ?? j['nombre']?.toString() ?? '';
    final precioNum = j['product_price'];
    final precio = precioNum is num
        ? precioNum.toDouble()
        : double.tryParse('${precioNum ?? 0}') ?? 0.0;
    final imagen =
        j['product_image']?.toString() ?? j['imagen']?.toString() ?? '';
    final estado = j['product_state']?.toString() ?? 'Activo';
    final categoria = (j['categoria']?.toString() ?? '').isEmpty
        ? 'General'
        : j['categoria'].toString();
    return Producto(
      id: id,
      nombre: nombre,
      categoria: categoria,
      precio: precio,
      imagenUrl: imagen,
      estado: estado,
    );
  }

  Map<String, dynamic> toAddJson() => {
    'product_name': nombre,
    'product_price': precio,
    'product_image': imagenUrl,
  };

  Map<String, dynamic> toEditJson() => {
    'product_id': id,
    'product_name': nombre,
    'product_price': precio,
    'product_image': imagenUrl,
    'product_state': estado,
  };
}
