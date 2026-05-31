import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

// Modelo para cada caja en la pila LIFO
class Caja {
  final int correlativo;
  final String fechaIngreso;

  Caja({required this.correlativo, required this.fechaIngreso});

  factory Caja.fromJson(Map<String, dynamic> json) {
    return Caja(
      correlativo: json['correlativo'] ?? json['id'] ?? 0,
      fechaIngreso: json['fechaIngreso'] ?? json['fecha_ingreso'] ?? '',
    );
  }
}

class AlmacenScreen extends StatefulWidget {
  const AlmacenScreen({super.key});

  @override
  State<AlmacenScreen> createState() => _AlmacenScreenState();
}

class _AlmacenScreenState extends State<AlmacenScreen> {
  List<Caja> _cajas = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarCajas();
  }

  // Obtiene la pila completa de cajas desde el backend
  Future<void> _cargarCajas() async {
    setState(() => _cargando = true);
    try {
      final url = '$baseUrl/api/almacen/cajas';
      debugPrint('[Almacen] GET $url');
      final response = await http.get(Uri.parse(url));
      debugPrint('[Almacen] GET status: ${response.statusCode}');
      debugPrint('[Almacen] GET body: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _cajas = data.map((e) => Caja.fromJson(e)).toList();
        });
      } else {
        _mostrarError('Error al cargar las cajas: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[Almacen] GET error: $e');
      _mostrarError('Sin conexión con el servidor');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // Envía al backend la cantidad de cajas a agregar (push LIFO)
  Future<void> _agregarCajas(int cantidad) async {
    try {
      final url = '$baseUrl/api/almacen/agregar';
      debugPrint('[Almacen] POST $url body: {"cantidad": $cantidad}');
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'cantidad': cantidad}),
      );
      debugPrint('[Almacen] POST status: ${response.statusCode}');
      debugPrint('[Almacen] POST body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        await _cargarCajas();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cajas agregadas correctamente'),
              backgroundColor: Color(0xFF388E3C),
            ),
          );
        }
      } else {
        _mostrarError('Error al agregar cajas: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[Almacen] POST error: $e');
      _mostrarError('Sin conexión con el servidor');
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: const Color(0xFFD32F2F),
      ),
    );
  }

  // Muestra diálogo para ingresar la cantidad de cajas a agregar
  Future<void> _mostrarDialogoAgregar() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar Cajas'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Cantidad de cajas',
              prefixIcon: const Icon(Icons.inventory_2_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF263238)),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Ingrese una cantidad';
              final n = int.tryParse(value);
              if (n == null || n <= 0) return 'Ingrese un número entero positivo';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final cantidad = int.parse(controller.text);
                Navigator.pop(ctx);
                _agregarCajas(cantidad);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC107),
              foregroundColor: const Color(0xFF212121),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );

    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Almacén',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _cargarCajas,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Sección: Pila de Cajas ──────────────────────────────
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado con ícono
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00BCD4).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.warehouse_outlined,
                              color: Color(0xFF00BCD4),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Pila de Cajas (LIFO)',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF212121),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Botones de acción
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _mostrarDialogoAgregar,
                              icon: const Icon(Icons.add),
                              label: const Text('Agregar Cajas'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFC107),
                                foregroundColor: const Color(0xFF212121),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _cargarCajas,
                              icon: const Icon(Icons.list),
                              label: const Text('Ver Pila'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF263238),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Lista de cajas de la pila
                      if (_cargando)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: CircularProgressIndicator(
                              color: Color(0xFF263238),
                            ),
                          ),
                        )
                      else if (_cajas.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'No hay cajas en la pila',
                              style: TextStyle(
                                color: Color(0xFF757575),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _cajas.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final caja = _cajas[index];
                            // El primer elemento es el tope de la pila (LIFO)
                            final esTope = index == 0;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: esTope
                                    ? const Color(0xFFFFC107)
                                    : const Color(0xFF263238).withValues(alpha: 0.08),
                                child: Icon(
                                  Icons.inventory_2_outlined,
                                  size: 20,
                                  color: esTope
                                      ? const Color(0xFF263238)
                                      : const Color(0xFF757575),
                                ),
                              ),
                              title: Text(
                                'Caja #${caja.correlativo}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF212121),
                                ),
                              ),
                              subtitle: Text(
                                'Ingreso: ${caja.fechaIngreso}',
                                style: const TextStyle(
                                  color: Color(0xFF757575),
                                  fontSize: 12,
                                ),
                              ),
                              trailing: esTope
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFC107),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'TOPE',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF263238),
                                        ),
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // ── Sección: Estadísticas ───────────────────────────────
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estadísticas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Contador total de cajas
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF263238),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total de cajas disponibles',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${_cajas.length}',
                              style: const TextStyle(
                                color: Color(0xFFFFC107),
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Descripción del sistema LIFO
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00BCD4).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF00BCD4).withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 18,
                              color: Color(0xFF00BCD4),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Sistema LIFO (Last In, First Out): la última caja '
                                'ingresada es la primera en salir. Ideal para '
                                'gestionar el stock de productos enlatados con '
                                'rotación por fecha de ingreso.',
                                style: TextStyle(
                                  color: Color(0xFF212121),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
