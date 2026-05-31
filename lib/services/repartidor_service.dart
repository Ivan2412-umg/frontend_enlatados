import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/repartidor.dart';

class RepartidorService {
  static const _path = '$baseUrl/api/repartidores';

  Future<List<Repartidor>> getAll() async {
    final response = await http.get(Uri.parse(_path));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Repartidor.fromJson(e)).toList();
    }
    throw Exception('Error al obtener repartidores: ${response.statusCode}');
  }

  Future<Repartidor> getById(int id) async {
    final response = await http.get(Uri.parse('$_path/$id'));
    if (response.statusCode == 200) {
      return Repartidor.fromJson(jsonDecode(response.body));
    }
    throw Exception('Repartidor no encontrado');
  }

  Future<Repartidor> create(Repartidor repartidor) async {
    final response = await http.post(
      Uri.parse(_path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(repartidor.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Repartidor.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear repartidor: ${response.statusCode}');
  }

  Future<Repartidor> update(int id, Repartidor repartidor) async {
    final response = await http.put(
      Uri.parse('$_path/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(repartidor.toJson()),
    );
    if (response.statusCode == 200) {
      return Repartidor.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar repartidor: ${response.statusCode}');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_path/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar repartidor: ${response.statusCode}');
    }
  }

  Future<List<Repartidor>> getDisponibles() async {
    final response = await http.get(Uri.parse('$_path/disponibles'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Repartidor.fromJson(e)).toList();
    }
    throw Exception('Error al obtener repartidores disponibles');
  }
}
