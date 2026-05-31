class Repartidor {
  final int? dpi;
  final String nombre;
  final String apellidos;
  final String tipoLicencia;
  final String numeroTelefono;

  Repartidor({
    this.dpi,
    required this.nombre,
    required this.apellidos,
    required this.tipoLicencia,
    required this.numeroTelefono,
  });

  factory Repartidor.fromJson(Map<String, dynamic> json) {
    return Repartidor(
      dpi: json['dpi'] as int?,
      nombre: json['nombre'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      tipoLicencia: json['tipoLicencia'] as String? ?? 'A',
      numeroTelefono: json['numeroTelefono'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (dpi != null) 'dpi': dpi,
      'nombre': nombre,
      'apellidos': apellidos,
      'tipoLicencia': tipoLicencia,
      'numeroTelefono': numeroTelefono,
    };
  }
}
