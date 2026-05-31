import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/usuario.dart';

class UsuarioService {
  static const _path = '$baseUrl/api/usuarios';

  Future<List<Usuario>> getAll() async {
    final response = await http.get(Uri.parse(_path));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Usuario.fromJson(e)).toList();
    }
    throw Exception('Error al obtener usuarios: ${response.statusCode}');
  }

  Future<Usuario> getById(int id) async {
    final response = await http.get(Uri.parse('$_path/$id'));
    if (response.statusCode == 200) {
      return Usuario.fromJson(jsonDecode(response.body));
    }
    throw Exception('Usuario no encontrado');
  }

  Future<Usuario> create(Usuario usuario) async {
    final response = await http.post(
      Uri.parse(_path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(usuario.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Usuario.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear usuario: ${response.statusCode}');
  }

  Future<Usuario> update(int id, Usuario usuario) async {
    final response = await http.put(
      Uri.parse('$_path/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(usuario.toJson()),
    );
    if (response.statusCode == 200) {
      return Usuario.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar usuario: ${response.statusCode}');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_path/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar usuario: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>?> login(
    String id,
    String contrasena,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/api/usuarios/login');
      final body = jsonEncode({'id': int.parse(id), 'contrasena': contrasena});

      debugPrint('[Login] URL: $url');
      debugPrint('[Login] Body: $body');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('[Login] Status: ${response.statusCode}');
      debugPrint('[Login] Response: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('[Login] Error: $e');
      return null;
    }
  }
}
