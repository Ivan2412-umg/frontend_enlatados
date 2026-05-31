import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/repartidor.dart';

// ══════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — lista de repartidores
// ══════════════════════════════════════════════════════════════════
class RepartidoresScreen extends StatefulWidget {
  const RepartidoresScreen({super.key});

  @override
  State<RepartidoresScreen> createState() => _RepartidoresScreenState();
}

class _RepartidoresScreenState extends State<RepartidoresScreen> {
  List<Repartidor> _repartidores = [];
  List<Repartidor> _repartidoresFiltrados = [];
  bool _cargando = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarRepartidores();
    // Escucha cambios en el buscador para filtrar localmente
    _searchController.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Obtiene todos los repartidores desde el backend
  Future<void> _cargarRepartidores() async {
    setState(() => _cargando = true);
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/repartidores'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _repartidores = data.map((e) => Repartidor.fromJson(e)).toList();
          _filtrar();
        });
      } else {
        _mostrarError('Error al cargar repartidores: ${response.statusCode}');
      }
    } catch (_) {
      _mostrarError('Sin conexión con el servidor');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // Filtra la lista localmente por nombre o DPI sin llamar al backend
  void _filtrar() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _repartidoresFiltrados = _repartidores.where((r) {
        return r.nombre.toLowerCase().contains(query) ||
            (r.dpi?.toString() ?? '').contains(query);
      }).toList();
    });
  }

  // Muestra confirmación y elimina el repartidor
  Future<void> _eliminarRepartidor(Repartidor repartidor) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Repartidor'),
        content: Text('¿Desea eliminar a ${repartidor.nombre}?'),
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
        Uri.parse('$baseUrl/api/repartidores/${repartidor.dpi}'),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        await _cargarRepartidores();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Repartidor eliminado correctamente'),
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
  Future<void> _abrirFormulario({Repartidor? repartidor}) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _FormularioRepartidorScreen(repartidor: repartidor),
      ),
    );
    if (guardado == true) await _cargarRepartidores();
  }

  // Devuelve el color del badge según el tipo de licencia
  Color _colorLicencia(String licencia) {
    switch (licencia.toUpperCase()) {
      case 'A':
        return const Color(0xFF4CAF50);
      case 'B':
        return const Color(0xFF2196F3);
      case 'C':
        return const Color(0xFFFF9800);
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
          'Repartidores',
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
                hintText: 'Buscar por nombre o DPI...',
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
          // ── Lista de repartidores ──────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: _cargarRepartidores,
              child: _cargando
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF263238),
                      ),
                    )
                  : _repartidoresFiltrados.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text(
                                'No hay repartidores registrados',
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
                          itemCount: _repartidoresFiltrados.length,
                          itemBuilder: (context, index) {
                            final rep = _repartidoresFiltrados[index];
                            final inicial = rep.nombre.isNotEmpty
                                ? rep.nombre[0].toUpperCase()
                                : '?';
                            final colorLic =
                                _colorLicencia(rep.tipoLicencia);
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
                                    // Avatar circular azul con inicial del nombre
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: const Color(0xFF2196F3),
                                      child: Text(
                                        inicial,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Datos del repartidor
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${rep.nombre} ${rep.apellidos}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF212121),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          _InfoRow(
                                            icono: Icons.badge_outlined,
                                            texto: 'DPI: ${rep.dpi ?? '-'}',
                                          ),
                                          const SizedBox(height: 4),
                                          // Badge de tipo de licencia con color
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.drive_eta_outlined,
                                                size: 14,
                                                color: Color(0xFF757575),
                                              ),
                                              const SizedBox(width: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: colorLic.withValues(
                                                    alpha: 0.15,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color: colorLic.withValues(
                                                      alpha: 0.5,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  'Licencia ${rep.tipoLicencia.toUpperCase()}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: colorLic,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          _InfoRow(
                                            icono: Icons.phone_outlined,
                                            texto: rep.numeroTelefono,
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
                                          onPressed: () => _abrirFormulario(
                                            repartidor: rep,
                                          ),
                                          tooltip: 'Editar',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Color(0xFFD32F2F),
                                          ),
                                          onPressed: () =>
                                              _eliminarRepartidor(rep),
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

// Widget auxiliar para filas de información con ícono
class _InfoRow extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _InfoRow({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icono, size: 14, color: const Color(0xFF757575)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(fontSize: 13, color: Color(0xFF757575)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// FORMULARIO — crear o editar repartidor (misma navegación push)
// ══════════════════════════════════════════════════════════════════
class _FormularioRepartidorScreen extends StatefulWidget {
  final Repartidor? repartidor;

  const _FormularioRepartidorScreen({this.repartidor});

  @override
  State<_FormularioRepartidorScreen> createState() =>
      _FormularioRepartidorScreenState();
}

class _FormularioRepartidorScreenState
    extends State<_FormularioRepartidorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dpiController;
  late final TextEditingController _nombreController;
  late final TextEditingController _apellidosController;
  late final TextEditingController _telefonoController;
  String _licenciaSeleccionada = 'A';
  bool _guardando = false;

  static const List<String> _tiposLicencia = ['A', 'B', 'C'];

  bool get _esEdicion => widget.repartidor != null;

  @override
  void initState() {
    super.initState();
    final r = widget.repartidor;
    _dpiController = TextEditingController(text: r?.dpi?.toString() ?? '');
    _nombreController = TextEditingController(text: r?.nombre ?? '');
    _apellidosController = TextEditingController(text: r?.apellidos ?? '');
    _telefonoController = TextEditingController(
      text: r?.numeroTelefono ?? '',
    );
    // Usa la licencia existente si es válida, si no usa 'A' por defecto
    _licenciaSeleccionada =
        _tiposLicencia.contains(r?.tipoLicencia.toUpperCase())
            ? r!.tipoLicencia.toUpperCase()
            : 'A';
  }

  @override
  void dispose() {
    _dpiController.dispose();
    _nombreController.dispose();
    _apellidosController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final repartidor = Repartidor(
      dpi: int.tryParse(_dpiController.text.trim()),
      nombre: _nombreController.text.trim(),
      apellidos: _apellidosController.text.trim(),
      tipoLicencia: _licenciaSeleccionada,
      numeroTelefono: _telefonoController.text.trim(),
    );

    try {
      final http.Response response;
      if (_esEdicion) {
        // PUT para actualizar repartidor existente
        response = await http.put(
          Uri.parse('$baseUrl/api/repartidores/${repartidor.dpi}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(repartidor.toJson()),
        );
      } else {
        // POST para crear nuevo repartidor
        response = await http.post(
          Uri.parse('$baseUrl/api/repartidores'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(repartidor.toJson()),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _esEdicion
                    ? 'Repartidor actualizado correctamente'
                    : 'Repartidor creado correctamente',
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
          _esEdicion ? 'Editar Repartidor' : 'Nuevo Repartidor',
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
              // Campo DPI — deshabilitado al editar
              TextFormField(
                controller: _dpiController,
                enabled: !_esEdicion,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('DPI', Icons.badge_outlined),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingrese el DPI';
                  if (int.tryParse(v.trim()) == null) {
                    return 'El DPI debe ser numérico';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Campo Nombre
              TextFormField(
                controller: _nombreController,
                decoration:
                    _inputDecoration('Nombre', Icons.person_outline),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Ingrese el nombre'
                        : null,
              ),
              const SizedBox(height: 16),
              // Campo Apellidos
              TextFormField(
                controller: _apellidosController,
                decoration:
                    _inputDecoration('Apellidos', Icons.person_outline),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Ingrese los apellidos'
                        : null,
              ),
              const SizedBox(height: 16),
              // Dropdown para seleccionar el tipo de licencia
              DropdownButtonFormField<String>(
                initialValue: _licenciaSeleccionada,
                decoration: _inputDecoration(
                  'Tipo de Licencia',
                  Icons.drive_eta_outlined,
                ),
                items: _tiposLicencia
                    .map(
                      (tipo) => DropdownMenuItem(
                        value: tipo,
                        child: Text('Licencia $tipo'),
                      ),
                    )
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) _licenciaSeleccionada = valor;
                },
              ),
              const SizedBox(height: 16),
              // Campo Teléfono
              TextFormField(
                controller: _telefonoController,
                keyboardType: TextInputType.phone,
                decoration:
                    _inputDecoration('Teléfono', Icons.phone_outlined),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Ingrese el teléfono'
                        : null,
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
                          'Guardar Repartidor',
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
