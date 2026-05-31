import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/vehiculo.dart';

// ══════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — lista de vehículos
// ══════════════════════════════════════════════════════════════════
class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  List<Vehiculo> _vehiculos = [];
  List<Vehiculo> _vehiculosFiltrados = [];
  bool _cargando = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarVehiculos();
    // Escucha cambios en el buscador para filtrar localmente
    _searchController.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Obtiene todos los vehículos desde el backend
  Future<void> _cargarVehiculos() async {
    setState(() => _cargando = true);
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/vehiculos'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _vehiculos = data.map((e) => Vehiculo.fromJson(e)).toList();
          _filtrar();
        });
      } else {
        _mostrarError('Error al cargar vehículos: ${response.statusCode}');
      }
    } catch (_) {
      _mostrarError('Sin conexión con el servidor');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // Filtra la lista localmente por placa o marca sin llamar al backend
  void _filtrar() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _vehiculosFiltrados = _vehiculos.where((v) {
        return v.placa.toLowerCase().contains(query) ||
            v.marca.toLowerCase().contains(query);
      }).toList();
    });
  }

  // Muestra confirmación y elimina el vehículo
  Future<void> _eliminarVehiculo(Vehiculo vehiculo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Vehículo'),
        content: Text(
          '¿Desea eliminar el vehículo con placa ${vehiculo.placa}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/vehiculos/${vehiculo.placa}'),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        await _cargarVehiculos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vehículo eliminado correctamente'),
              backgroundColor: Color(0xFF388E3C),
            ),
          );
        }
      } else {
        _mostrarError('Error al eliminar: ${response.statusCode}');
      }
    } catch (_) {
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

  // Abre el formulario y recarga la lista si se guardó algo
  Future<void> _abrirFormulario({Vehiculo? vehiculo}) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _FormularioVehiculoScreen(vehiculo: vehiculo),
      ),
    );
    if (guardado == true) await _cargarVehiculos();
  }

  // Devuelve el color del badge según el tipo de transmisión
  Color _colorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'automático':
      case 'automatico':
        return const Color(0xFF2196F3);
      default:
        return const Color(0xFF757575);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Vehículos',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        backgroundColor: const Color(0xFFFFC107),
        foregroundColor: const Color(0xFF263238),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // ── Barra de búsqueda ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por placa o marca...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF263238)),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          // ── Lista de vehículos ─────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: _cargarVehiculos,
              child: _cargando
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF263238),
                      ),
                    )
                  : _vehiculosFiltrados.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text(
                                'No hay vehículos registrados',
                                style: TextStyle(
                                  color: Color(0xFF757575),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                          itemCount: _vehiculosFiltrados.length,
                          itemBuilder: (context, index) {
                            final v = _vehiculosFiltrados[index];
                            final colorBadge =
                                _colorTipo(v.tipoTransmision);
                            return Card(
                              elevation: 0,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Ícono de carro naranja sobre fondo claro
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFFF9800,
                                        ).withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.directions_car_outlined,
                                        color: Color(0xFFFF9800),
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Datos del vehículo
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Placa como llave principal
                                          Text(
                                            v.placa,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF212121),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          // Marca, modelo, año y color
                                          Text(
                                            '${v.marca} ${v.modelo} ${v.anio} · ${v.color}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF757575),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          // Badge tipo de transmisión
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: colorBadge.withValues(
                                                alpha: 0.12,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: colorBadge.withValues(
                                                  alpha: 0.4,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              v.tipoTransmision,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: colorBadge,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Botones editar y eliminar
                                    Column(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: Color(0xFFFFC107),
                                          ),
                                          onPressed: () =>
                                              _abrirFormulario(vehiculo: v),
                                          tooltip: 'Editar',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Color(0xFFD32F2F),
                                          ),
                                          onPressed: () =>
                                              _eliminarVehiculo(v),
                                          tooltip: 'Eliminar',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// FORMULARIO — crear o editar vehículo (misma navegación push)
// ══════════════════════════════════════════════════════════════════
class _FormularioVehiculoScreen extends StatefulWidget {
  final Vehiculo? vehiculo;

  const _FormularioVehiculoScreen({this.vehiculo});

  @override
  State<_FormularioVehiculoScreen> createState() =>
      _FormularioVehiculoScreenState();
}

class _FormularioVehiculoScreenState
    extends State<_FormularioVehiculoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _placaController;
  late final TextEditingController _marcaController;
  late final TextEditingController _modeloController;
  late final TextEditingController _colorController;
  late final TextEditingController _anioController;
  String _tipoSeleccionado = 'Automático';
  bool _guardando = false;

  static const List<String> _tiposTransmision = ['Automático', 'Mecánico'];

  bool get _esEdicion => widget.vehiculo != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vehiculo;
    _placaController = TextEditingController(text: v?.placa ?? '');
    _marcaController = TextEditingController(text: v?.marca ?? '');
    _modeloController = TextEditingController(text: v?.modelo ?? '');
    _colorController = TextEditingController(text: v?.color ?? '');
    _anioController = TextEditingController(
      text: v?.anio != null && v!.anio > 0 ? v.anio.toString() : '',
    );
    // Usa el tipo existente si coincide con las opciones, si no usa 'Automático'
    _tipoSeleccionado =
        _tiposTransmision.contains(v?.tipoTransmision)
            ? v!.tipoTransmision
            : 'Automático';
  }

  @override
  void dispose() {
    _placaController.dispose();
    _marcaController.dispose();
    _modeloController.dispose();
    _colorController.dispose();
    _anioController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final vehiculo = Vehiculo(
      placa: _placaController.text.trim().toUpperCase(),
      marca: _marcaController.text.trim(),
      modelo: _modeloController.text.trim(),
      color: _colorController.text.trim(),
      tipoTransmision: _tipoSeleccionado,
      anio: int.tryParse(_anioController.text.trim()) ?? 0,
    );

    try {
      final http.Response response;
      if (_esEdicion) {
        // PUT para actualizar vehículo existente usando la placa como llave
        response = await http.put(
          Uri.parse('$baseUrl/api/vehiculos/${vehiculo.placa}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(vehiculo.toJson()),
        );
      } else {
        // POST para registrar nuevo vehículo
        response = await http.post(
          Uri.parse('$baseUrl/api/vehiculos'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(vehiculo.toJson()),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _esEdicion
                    ? 'Vehículo actualizado correctamente'
                    : 'Vehículo registrado correctamente',
              ),
              backgroundColor: const Color(0xFF388E3C),
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al guardar: ${response.statusCode}'),
              backgroundColor: const Color(0xFFD32F2F),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sin conexión con el servidor'),
            backgroundColor: Color(0xFFD32F2F),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  InputDecoration _inputDecoration(String label, IconData icono) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icono),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF263238)),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _esEdicion ? 'Editar Vehículo' : 'Nuevo Vehículo',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Campo Placa — deshabilitado al editar (es la llave única)
              TextFormField(
                controller: _placaController,
                enabled: !_esEdicion,
                textCapitalization: TextCapitalization.characters,
                decoration: _inputDecoration(
                  'Placa',
                  Icons.confirmation_number_outlined,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingrese la placa' : null,
              ),
              const SizedBox(height: 16),
              // Campo Marca
              TextFormField(
                controller: _marcaController,
                decoration: _inputDecoration(
                  'Marca',
                  Icons.branding_watermark_outlined,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingrese la marca' : null,
              ),
              const SizedBox(height: 16),
              // Campo Modelo
              TextFormField(
                controller: _modeloController,
                decoration: _inputDecoration(
                  'Modelo',
                  Icons.directions_car_outlined,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Ingrese el modelo'
                        : null,
              ),
              const SizedBox(height: 16),
              // Campo Color
              TextFormField(
                controller: _colorController,
                decoration: _inputDecoration('Color', Icons.palette_outlined),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingrese el color' : null,
              ),
              const SizedBox(height: 16),
              // Dropdown tipo de transmisión
              DropdownButtonFormField<String>(
                initialValue: _tipoSeleccionado,
                decoration: _inputDecoration(
                  'Tipo de Transmisión',
                  Icons.settings_outlined,
                ),
                items: _tiposTransmision
                    .map(
                      (tipo) =>
                          DropdownMenuItem(value: tipo, child: Text(tipo)),
                    )
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) _tipoSeleccionado = valor;
                },
              ),
              const SizedBox(height: 16),
              // Campo Año
              TextFormField(
                controller: _anioController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration(
                  'Año',
                  Icons.calendar_today_outlined,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingrese el año';
                  final anio = int.tryParse(v.trim());
                  if (anio == null || anio < 1900 || anio > 2100) {
                    return 'Ingrese un año válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              // Botón guardar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: const Color(0xFF212121),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _guardando
                      ? const CircularProgressIndicator(
                          color: Color(0xFF212121),
                        )
                      : const Text(
                          'Guardar Vehículo',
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
      ),
    );
  }
}
