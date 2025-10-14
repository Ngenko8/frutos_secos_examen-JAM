class Categoria {
  final int id;
  final String nombre;
  final String estado;

  const Categoria({
    required this.id,
    required this.nombre,
    this.estado = 'Activa',
  });

  factory Categoria.fromJson(Map<String, dynamic> j) {
    return Categoria(
      id: int.tryParse('${j['category_id'] ?? j['id'] ?? 0}') ?? 0,
      nombre: j['category_name']?.toString() ?? j['nombre']?.toString() ?? '',
      estado:
          j['category_state']?.toString() ??
          j['estado']?.toString() ??
          'Activa',
    );
  }

  Map<String, dynamic> toAddJson() => {'category_name': nombre};

  Map<String, dynamic> toEditJson() => {
    'category_id': id,
    'category_name': nombre,
    'category_state': estado,
  };
}
