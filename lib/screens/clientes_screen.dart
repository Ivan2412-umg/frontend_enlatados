import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cliente.dart';

// ══════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — lista de clientes
// ══════════════════════════════════════════════════════════════════
class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  List<Cliente> _clientes = [];
  List<Cliente> _clientesFiltrados = [];
  bool _cargando = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarClientes();
    // Escucha cambios en el buscador para filtrar localmente
    _searchController.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Obtiene todos los clientes desde el backend
  Future<void> _cargarClientes() async {
    setState(() => _cargando = true);
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/clientes'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _clientes = data.map((e) => Cliente.fromJson(e)).toList();
          _filtrar();
        });
      } else {
        _mostrarError('Error al cargar clientes: ${response.statusCode}');
      }
    } catch (_) {
      _mostrarError('Sin conexión con el servidor');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // Filtra la lista localmente por nombre o DPI (id) sin llamar al backend
  void _filtrar() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _clientesFiltrados = _clientes.where((c) {
        return c.nombre.toLowerCase().contains(query) ||
            (c.dpi?.toString() ?? '').contains(query);
      }).toList();
    });
  }

  // Muestra diálogo de confirmación y elimina el cliente
  Future<void> _eliminarCliente(Cliente cliente) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Cliente'),
        content: Text('¿Desea eliminar a ${cliente.nombre}?'),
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
        Uri.parse('$baseUrl/api/clientes/${cliente.dpi}'),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        await _cargarClientes();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cliente eliminado correctamente'),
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
  Future<void> _abrirFormulario({Cliente? cliente}) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _FormularioClienteScreen(cliente: cliente),
      ),
    );
    if (guardado == true) await _cargarClientes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Clientes',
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
          // ── Lista de clientes ──────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: _cargarClientes,
              child: _cargando
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF263238),
                      ),
                    )
                  : _clientesFiltrados.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text(
                                'No hay clientes registrados',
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
                          itemCount: _clientesFiltrados.length,
                          itemBuilder: (context, index) {
                            final cliente = _clientesFiltrados[index];
                            final inicial = cliente.nombre.isNotEmpty
                                ? cliente.nombre[0].toUpperCase()
                                : '?';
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
                                    // Avatar circular con inicial del nombre
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: const Color(0xFFFFC107),
                                      child: Text(
                                        inicial,
                                        style: const TextStyle(
                                          color: Color(0xFF263238),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Datos del cliente
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            cliente.nombre,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF212121),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          _InfoRow(
                                            icono: Icons.badge_outlined,
                                            texto: 'DPI: ${cliente.dpi ?? '-'}',
                                          ),
                                          _InfoRow(
                                            icono: Icons.phone_outlined,
                                            texto: cliente.numeroTelefono,
                                          ),
                                          _InfoRow(
                                            icono: Icons.location_on_outlined,
                                            texto: cliente.direccion,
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
                                              _abrirFormulario(cliente: cliente),
                                          tooltip: 'Editar',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Color(0xFFD32F2F),
                                          ),
                                          onPressed: () =>
                                              _eliminarCliente(cliente),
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
// FORMULARIO — crear o editar cliente (misma navegación push)
// ══════════════════════════════════════════════════════════════════
class _FormularioClienteScreen extends StatefulWidget {
  final Cliente? cliente;

  const _FormularioClienteScreen({this.cliente});

  @override
  State<_FormularioClienteScreen> createState() =>
      _FormularioClienteScreenState();
}

class _FormularioClienteScreenState
    extends State<_FormularioClienteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dpiController;
  late final TextEditingController _nombreController;
  late final TextEditingController _apellidosController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _direccionController;
  bool _guardando = false;

  bool get _esEdicion => widget.cliente != null;

  @override
  void initState() {
    super.initState();
    final c = widget.cliente;
    _dpiController = TextEditingController(text: c?.dpi?.toString() ?? '');
    _nombreController = TextEditingController(text: c?.nombre ?? '');
    _apellidosController = TextEditingController(text: c?.apellidos ?? '');
    _telefonoController = TextEditingController(text: c?.numeroTelefono ?? '');
    _direccionController = TextEditingController(text: c?.direccion ?? '');
  }

  @override
  void dispose() {
    _dpiController.dispose();
    _nombreController.dispose();
    _apellidosController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final cliente = Cliente(
      dpi: int.tryParse(_dpiController.text.trim()),
      nombre: _nombreController.text.trim(),
      apellidos: _apellidosController.text.trim(),
      numeroTelefono: _telefonoController.text.trim(),
      direccion: _direccionController.text.trim(),
    );

    try {
      final http.Response response;
      if (_esEdicion) {
        // PUT para actualizar cliente existente
        response = await http.put(
          Uri.parse('$baseUrl/api/clientes/${cliente.dpi}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(cliente.toJson()),
        );
      } else {
        // POST para crear nuevo cliente
        response = await http.post(
          Uri.parse('$baseUrl/api/clientes'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(cliente.toJson()),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _esEdicion
                    ? 'Cliente actualizado correctamente'
                    : 'Cliente creado correctamente',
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
          _esEdicion ? 'Editar Cliente' : 'Nuevo Cliente',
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
                decoration: _inputDecoration('Nombre', Icons.person_outline),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingrese el nombre' : null,
              ),
              const SizedBox(height: 16),
              // Campo Apellidos
              TextFormField(
                controller: _apellidosController,
                decoration: _inputDecoration(
                  'Apellidos',
                  Icons.person_outline,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Ingrese los apellidos'
                        : null,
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
              const SizedBox(height: 16),
              // Campo Dirección
              TextFormField(
                controller: _direccionController,
                decoration:
                    _inputDecoration('Dirección', Icons.location_on_outlined),
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Ingrese la dirección'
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
                          'Guardar Cliente',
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
