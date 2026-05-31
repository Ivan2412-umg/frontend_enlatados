import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cliente.dart';

class ClienteService {
  static const _path = '$baseUrl/api/clientes';

  Future<List<Cliente>> getAll() async {
    final response = await http.get(Uri.parse(_path));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Cliente.fromJson(e)).toList();
    }
    throw Exception('Error al obtener clientes: ${response.statusCode}');
  }

  Future<Cliente> getById(int id) async {
    final response = await http.get(Uri.parse('$_path/$id'));
    if (response.statusCode == 200) {
      return Cliente.fromJson(jsonDecode(response.body));
    }
    throw Exception('Cliente no encontrado');
  }

  Future<Cliente> create(Cliente cliente) async {
    final response = await http.post(
      Uri.parse(_path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(cliente.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Cliente.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear cliente: ${response.statusCode}');
  }

  Future<Cliente> update(int id, Cliente cliente) async {
    final response = await http.put(
      Uri.parse('$_path/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(cliente.toJson()),
    );
    if (response.statusCode == 200) {
      return Cliente.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar cliente: ${response.statusCode}');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_path/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar cliente: ${response.statusCode}');
    }
  }
}
