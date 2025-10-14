import 'package:frutos_secos/models/categoria.dart';
import 'package:frutos_secos/services/api_client.dart';

class CategoriasService {
  static const String _list = '/ejemplos/category_list_rest/';
  static const String _add = '/ejemplos/category_add_rest/';
  static const String _edit = '/ejemplos/category_edit_rest/';
  static const String _del = '/ejemplos/category_del_rest/';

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
        data['categories'],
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

  static Future<List<Categoria>> listar() async {
    final data = await ApiClient.getJson(_list);
    final list = _pickList(data, 'Categorías');
    return list.map((e) => Categoria.fromJson(e)).toList();
  }

  static Future<void> agregar(Categoria c) async {
    await ApiClient.postJson(_add, c.toAddJson());
  }

  static Future<void> editar(Categoria c) async {
    await ApiClient.postJson(_edit, c.toEditJson());
  }

  static Future<void> eliminar(int id) async {
    await ApiClient.postJson(_del, {'category_id': id});
  }
}
