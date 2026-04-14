import 'dart:convert';
import 'package:http/http.dart' as http;

class DndApiService {
  static const String baseUrl = 'https://www.dnd5eapi.co/api/2014';

  Future<List<dynamic>> getClasses() async {
    final response = await http.get(Uri.parse('$baseUrl/classes'));
    final data = _decode(response);
    return data['results'] ?? [];
  }

  Future<Map<String, dynamic>> getClassDetail(String index) async {
    final response = await http.get(Uri.parse('$baseUrl/classes/$index'));
    return _decode(response);
  }

  Future<List<dynamic>> getSpells({String? name}) async {
    final url =
        (name != null && name.trim().isNotEmpty)
            ? '$baseUrl/spells?name=${Uri.encodeComponent(name)}'
            : '$baseUrl/spells';

    final response = await http.get(Uri.parse(url));
    final data = _decode(response);
    return data['results'] ?? [];
  }

  Future<Map<String, dynamic>> getSpellDetail(String index) async {
    final response = await http.get(Uri.parse('$baseUrl/spells/$index'));
    return _decode(response);
  }

  Future<List<dynamic>> getMonsters({String? name}) async {
    final url =
        (name != null && name.trim().isNotEmpty)
            ? '$baseUrl/monsters?name=${Uri.encodeComponent(name)}'
            : '$baseUrl/monsters';

    final response = await http.get(Uri.parse(url));
    final data = _decode(response);
    return data['results'] ?? [];
  }

  Future<Map<String, dynamic>> getMonsterDetail(String index) async {
    final response = await http.get(Uri.parse('$baseUrl/monsters/$index'));
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Erro na API: ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
