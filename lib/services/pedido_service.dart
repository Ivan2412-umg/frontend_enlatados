import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/pedido.dart';

class PedidoService {
  static const _path = '$baseUrl/api/pedidos';

  Future<List<Pedido>> getAll() async {
    final response = await http.get(Uri.parse(_path));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Pedido.fromJson(e)).toList();
    }
    throw Exception('Error al obtener pedidos: ${response.statusCode}');
  }

  Future<Pedido> getById(int id) async {
    final response = await http.get(Uri.parse('$_path/$id'));
    if (response.statusCode == 200) {
      return Pedido.fromJson(jsonDecode(response.body));
    }
    throw Exception('Pedido no encontrado');
  }

  Future<Pedido> create(Pedido pedido) async {
    final response = await http.post(
      Uri.parse(_path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(pedido.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Pedido.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear pedido: ${response.statusCode}');
  }

  Future<Pedido> update(int id, Pedido pedido) async {
    final response = await http.put(
      Uri.parse('$_path/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(pedido.toJson()),
    );
    if (response.statusCode == 200) {
      return Pedido.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar pedido: ${response.statusCode}');
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_path/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar pedido: ${response.statusCode}');
    }
  }

  Future<Pedido> cambiarEstado(int id, String nuevoEstado) async {
    final response = await http.patch(
      Uri.parse('$_path/$id/estado'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'estado': nuevoEstado}),
    );
    if (response.statusCode == 200) {
      return Pedido.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al cambiar estado del pedido: ${response.statusCode}');
  }

  Future<List<Pedido>> getByCliente(int clienteId) async {
    final response = await http.get(Uri.parse('$_path/cliente/$clienteId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Pedido.fromJson(e)).toList();
    }
    throw Exception('Error al obtener pedidos del cliente');
  }

  Future<List<Pedido>> getByRepartidor(int repartidorId) async {
    final response = await http.get(Uri.parse('$_path/repartidor/$repartidorId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Pedido.fromJson(e)).toList();
    }
    throw Exception('Error al obtener pedidos del repartidor');
  }
}
