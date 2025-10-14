import 'package:frutos_secos/models/proveedor.dart';
import 'package:frutos_secos/services/api_client.dart';

class ProveedoresService {
  static const String _list = '/ejemplos/provider_list_rest/';
  static const String _add = '/ejemplos/provider_add_rest/';
  static const String _edit = '/ejemplos/provider_edit_rest/';
  static const String _del = '/ejemplos/provider_del_rest/';

  static List<Map<String, dynamic>> _pickList(
    dynamic data,
    String nombreColeccion,
  ) {
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) {
      final err = data['error'] ?? data['detail'];
      if (err != null) throw Exception('$nombreColeccion: $err');

      final candidates = [
        data['data'],
        data['results'],
        data['providers'],
        data['items'],
      ];
      for (final c in candidates) {
        if (c is List) return c.cast<Map<String, dynamic>>();
      }
      for (final v in data.values) {
        if (v is List && (v.isEmpty || v.first is Map)) {
          return v.cast<Map<String, dynamic>>();
        }
      }
      return <Map<String, dynamic>>[];
    }
    throw Exception('$nombreColeccion: respuesta inesperada');
  }

  static Future<List<Proveedor>> listar() async {
    final data = await ApiClient.getJson(_list);
    final list = _pickList(data, 'Proveedores');
    return list.map((e) => Proveedor.fromJson(e)).toList();
  }

  static Future<void> agregar(Proveedor p) async {
    await ApiClient.postJson(_add, p.toAddJson());
  }

  static Future<void> editar(Proveedor p) async {
    await ApiClient.postJson(_edit, p.toEditJson());
  }

  static Future<void> eliminar(int id) async {
    await ApiClient.postJson(_del, {'provider_id': id});
  }
}
