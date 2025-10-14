class Proveedor {
  final int id;
  final String nombre;
  final String apellido;
  final String mail;
  final String estado;

  const Proveedor({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.mail,
    this.estado = 'Activo',
  });

  factory Proveedor.fromJson(Map<String, dynamic> j) {
    return Proveedor(
      id: int.tryParse('${j['provider_id'] ?? j['id'] ?? 0}') ?? 0,
      nombre: j['provider_name']?.toString() ?? '',
      apellido: j['provider_last_name']?.toString() ?? '',
      mail: j['provider_mail']?.toString() ?? '',
      estado: j['provider_state']?.toString() ?? 'Activo',
    );
  }

  Map<String, dynamic> toAddJson() => {
    'provider_name': nombre,
    'provider_last_name': apellido,
    'provider_mail': mail,
    'provider_state': estado,
  };

  Map<String, dynamic> toEditJson() => {
    'provider_id': id,
    'provider_name': nombre,
    'provider_last_name': apellido,
    'provider_mail': mail,
    'provider_state': estado,
  };
}
