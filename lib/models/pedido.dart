import 'cliente.dart';
import 'repartidor.dart';
import 'vehiculo.dart';

class Pedido {
  final int? numeroPedido;
  final String departamentoOrigen;
  final String departamentoDestino;
  final String fechaHoraInicio;
  final Cliente cliente;
  final Repartidor repartidor;
  final Vehiculo vehiculo;
  final int numeroCajas;
  final String estado;

  Pedido({
    this.numeroPedido,
    required this.departamentoOrigen,
    required this.departamentoDestino,
    required this.fechaHoraInicio,
    required this.cliente,
    required this.repartidor,
    required this.vehiculo,
    required this.numeroCajas,
    required this.estado,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      numeroPedido: json['numeroPedido'] as int?,
      departamentoOrigen: json['departamentoOrigen'] as String? ?? '',
      departamentoDestino: json['departamentoDestino'] as String? ?? '',
      fechaHoraInicio: json['fechaHoraInicio'] as String? ?? '',
      cliente: Cliente.fromJson(
        (json['cliente'] as Map<String, dynamic>?) ?? {},
      ),
      repartidor: Repartidor.fromJson(
        (json['repartidor'] as Map<String, dynamic>?) ?? {},
      ),
      vehiculo: Vehiculo.fromJson(
        (json['vehiculo'] as Map<String, dynamic>?) ?? {},
      ),
      numeroCajas: json['numeroCajas'] as int? ?? 0,
      estado: json['estado'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'departamentoOrigen': departamentoOrigen,
      'departamentoDestino': departamentoDestino,
      'numeroCajas': numeroCajas,
      'clienteId': cliente.dpi,
      'repartidorId': repartidor.dpi,
      'vehiculoPlaca': vehiculo.placa,
    };
  }
}
