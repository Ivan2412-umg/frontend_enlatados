import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../services/usuario_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _csvController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingCSV = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _idController.dispose();
    _contrasenaController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final usuario = await UsuarioService.login(
        _idController.text.trim(),
        _contrasenaController.text.trim(),
      );

      if (usuario != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('usuario_id', (usuario['id'] as int?) ?? 0);
        await prefs.setString(
          'usuario_nombre',
          (usuario['nombre'] as String?) ?? '',
        );
        await prefs.setString(
          'usuario_rol',
          (usuario['rol'] as String?) ?? '',
        );

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        if (mounted) _mostrarError();
      }
    } catch (_) {
      if (mounted) _mostrarError();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _mostrarError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ID o contraseña incorrectos'),
        backgroundColor: Color(0xFFD32F2F),
      ),
    );
  }

  // Muestra diálogo para ingresar CSV y luego lo envía al backend
  Future<void> _cargarCSV() async {
    _csvController.clear();

    // Mostrar diálogo y esperar si el usuario confirmó
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => _dialogoCSV(),
    );

    if (confirmar != true) return;

    final texto = _csvController.text.trim();
    if (texto.isEmpty) return;

    setState(() => _isLoadingCSV = true);

    try {
      // Convertir el texto CSV a bytes UTF-8 para enviarlo como archivo
      final Uint8List bytes = Uint8List.fromList(utf8.encode(texto));

      // Debug: mostrar exactamente lo que se envía al backend
      debugPrint('[CSV] Enviando a: $baseUrl/api/usuarios/cargar');
      debugPrint('[CSV] Contenido:\n$texto');
      debugPrint('[CSV] Bytes: ${bytes.length}');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/usuarios/cargar'),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'archivo',
          bytes,
          filename: 'usuarios.csv',
          contentType: MediaType('text', 'plain'),
        ),
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (!mounted) return;

      // Debug: ver la respuesta completa del backend
      debugPrint('[CSV] Status: ${response.statusCode}');
      debugPrint('[CSV] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final count = json['usuariosCargados'] ?? 0;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Usuarios cargados: $count usuarios'),
            backgroundColor: const Color(0xFF388E3C),
          ),
        );
      } else {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final mensaje =
            json['mensaje'] ?? json['error'] ?? 'Error al cargar el archivo';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje.toString()),
            backgroundColor: const Color(0xFFD32F2F),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al conectar con el servidor'),
            backgroundColor: Color(0xFFD32F2F),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingCSV = false);
    }
  }

  // Construye el AlertDialog para ingresar datos CSV manualmente
  Widget _dialogoCSV() {
    return AlertDialog(
      icon: const Icon(
        Icons.upload_file,
        color: Color(0xFF263238),
        size: 40,
      ),
      title: const Text('Cargar usuarios desde CSV'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ingresa los datos de usuarios en formato CSV',
            style: TextStyle(color: Color(0xFF757575), fontSize: 13),
          ),
          const SizedBox(height: 6),
          const Text(
            'ID;Nombre;Apellido;Contraseña',
            style: TextStyle(
              color: Color(0xFF263238),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _csvController,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: 'Datos CSV',
              hintText:
                  '12345;Juan;Garcia;pass123\n67890;Maria;Lopez;pass456',
              hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cada usuario en una línea separada',
            style: TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: Color(0xFF757575)),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF263238),
            foregroundColor: Colors.white,
          ),
          child: const Text('Cargar'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 80),
              // Logo MG
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF263238),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'MG',
                  style: TextStyle(
                    color: Color(0xFFFFC107),
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Enlatados MG',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF212121),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sistema de Distribución',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF757575),
                ),
              ),
              const SizedBox(height: 48),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Campo ID de Usuario
                    TextFormField(
                      controller: _idController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'ID de Usuario',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF263238),
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingrese su ID de usuario';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Campo Contraseña con toggle de visibilidad
                    TextFormField(
                      controller: _contrasenaController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF263238),
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingrese su contraseña';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    // Botón Iniciar Sesión
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _iniciarSesion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          foregroundColor: const Color(0xFF212121),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Color(0xFF212121),
                              )
                            : const Text(
                                'Iniciar Sesión',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Sección de carga inicial de datos ──────────────────────────
              const SizedBox(height: 32),
              // Divisor con etiqueta centrada
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: const Text(
                      'Carga inicial de datos',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 16),
              // Botón que abre el diálogo de ingreso CSV
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _isLoadingCSV ? null : _cargarCSV,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Color(0xFF263238),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _isLoadingCSV
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF263238),
                          ),
                        )
                      : const Icon(
                          Icons.upload_file_outlined,
                          color: Color(0xFF263238),
                        ),
                  label: const Text(
                    'Cargar usuarios desde CSV',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF263238),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Indicación del formato esperado
              const Text(
                'Formato: ID;Nombre;Apellido;Contraseña',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9E9E9E),
                ),
                textAlign: TextAlign.center,
              ),
              // ───────────────────────────────────────────────────────────────

              const SizedBox(height: 32),
              const Text(
                '© 2024 Enlatados MG',
                style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
