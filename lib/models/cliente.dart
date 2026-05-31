class Cliente {
  final int? dpi;
  final String nombre;
  final String apellidos;
  final String numeroTelefono;
  final String direccion;

  Cliente({
    this.dpi,
    required this.nombre,
    required this.apellidos,
    required this.numeroTelefono,
    required this.direccion,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      dpi: json['dpi'] as int?,
      nombre: json['nombre'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      numeroTelefono: json['numeroTelefono'] as String? ?? '',
      direccion: json['direccion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (dpi != null) 'dpi': dpi,
      'nombre': nombre,
      'apellidos': apellidos,
      'numeroTelefono': numeroTelefono,
      'direccion': direccion,
    };
  }
}
