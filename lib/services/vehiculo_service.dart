import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/vehiculo.dart';

class VehiculoService {
  static const _path = '$baseUrl/api/vehiculos';

  Future<List<Vehiculo>> getAll() async {
    final response = await http.get(Uri.parse(_path));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Vehiculo.fromJson(e)).toList();
    }
    throw Exception('Error al obtener vehículos: ${response.statusCode}');
  }

  Future<Vehiculo> getById(int id) async {
    final response = await http.get(Uri.parse('$_path/$id'));
    if (response.statusCode == 200) {
      return Vehiculo.fromJson(jsonDecode(response.body));
    }
    throw Exception('Vehículo no encontrado');
  }

  Future<Vehiculo> create(Vehiculo vehiculo) async {
    final response = await http.post(
      Uri.parse(_path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(vehiculo.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Vehiculo.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear vehículo: ${response.statusCode}');
  }

  Future<Vehiculo> update(int id, Vehiculo vehiculo) async {
    final response = await http.put(
      Uri.parse('$_path/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(vehiculo.toJson()),
    );
    if (response.statusCode == 200) {
      return Vehiculo.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar vehículo: ${response.statusCode}');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_path/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar vehículo: ${response.statusCode}');
    }
  }

  Future<List<Vehiculo>> getDisponibles() async {
    final response = await http.get(Uri.parse('$_path/disponibles'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Vehiculo.fromJson(e)).toList();
    }
    throw Exception('Error al obtener vehículos disponibles');
  }
}
