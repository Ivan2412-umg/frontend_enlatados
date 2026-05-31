class Vehiculo {
  final String placa;
  final String marca;
  final String modelo;
  final String color;
  final String tipoTransmision;
  final int anio;

  Vehiculo({
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.color,
    required this.tipoTransmision,
    required this.anio,
  });

  factory Vehiculo.fromJson(Map<String, dynamic> json) {
    return Vehiculo(
      placa: json['placa'] as String? ?? '',
      marca: json['marca'] as String? ?? '',
      modelo: json['modelo'] as String? ?? '',
      color: json['color'] as String? ?? '',
      tipoTransmision: json['tipoTransmision'] as String? ?? '',
      anio: json['anio'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'placa': placa,
      'marca': marca,
      'modelo': modelo,
      'color': color,
      'tipoTransmision': tipoTransmision,
      'anio': anio,
    };
  }
}
