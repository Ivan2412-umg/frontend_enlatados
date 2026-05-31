import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cliente.dart';
import '../models/pedido.dart';
import '../models/repartidor.dart';
import '../models/vehiculo.dart';

// ══════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — lista de pedidos
// ══════════════════════════════════════════════════════════════════
class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  List<Pedido> _pedidos = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() => _cargando = true);
    try {
      debugPrint('[Pedidos] GET $baseUrl/api/pedidos');
      final response = await http.get(Uri.parse('$baseUrl/api/pedidos'));
      debugPrint('[Pedidos] status: ${response.statusCode}');
      debugPrint('[Pedidos] body: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _pedidos = data.map((e) => Pedido.fromJson(e)).toList();
        });
      } else {
        _snackBar('Error al cargar pedidos: ${response.statusCode}', esError: true);
      }
    } catch (e) {
      debugPrint('[Pedidos] error: $e');
      _snackBar('Sin conexión con el servidor', esError: true);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _completarPedido(Pedido pedido) async {
    try {
      final url = '$baseUrl/api/pedidos/${pedido.numeroPedido}/completar';
      debugPrint('[Pedidos] PUT $url');
      final response = await http.put(Uri.parse(url));
      debugPrint('[Pedidos] completar status: ${response.statusCode}');
      if (!mounted) return;
      if (response.statusCode == 200) {
        _snackBar('Pedido completado correctamente');
        await _cargarPedidos();
      } else if (response.statusCode == 409) {
        _snackBar('El pedido ya está completado', esError: true);
      } else {
        _snackBar('Error al completar: ${response.statusCode}', esError: true);
      }
    } catch (e) {
      debugPrint('[Pedidos] completar error: $e');
      if (mounted) _snackBar('Sin conexión con el servidor', esError: true);
    }
  }

  void _snackBar(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor:
            esError ? const Color(0xFFD32F2F) : const Color(0xFF388E3C),
      ),
    );
  }

  Future<void> _abrirFormulario() async {
    final creado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const _FormularioPedidoScreen()),
    );
    if (creado == true) await _cargarPedidos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Pedidos',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        backgroundColor: const Color(0xFFFFC107),
        foregroundColor: const Color(0xFF263238),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _cargarPedidos,
        child: _cargando
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF263238)),
              )
            : _pedidos.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 64,
                              color: Color(0xFFBDBDBD),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No hay pedidos registrados',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF757575),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: _pedidos.length,
                    itemBuilder: (context, index) {
                      final pedido = _pedidos[index];
                      return _TarjetaPedido(
                        pedido: pedido,
                        onCompletar: pedido.estado.toUpperCase() == 'PENDIENTE'
                            ? () => _completarPedido(pedido)
                            : null,
                      );
                    },
                  ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// TARJETA DE PEDIDO
// ══════════════════════════════════════════════════════════════════
class _TarjetaPedido extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback? onCompletar;

  const _TarjetaPedido({required this.pedido, this.onCompletar});

  String _formatFecha(String raw) {
    try {
      final dt = DateTime.parse(raw);
      final d = dt.day.toString().padLeft(2, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final h = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '$d/$m/${dt.year}  $h:$min';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esPendiente = pedido.estado.toUpperCase() == 'PENDIENTE';
    final chipBg =
        esPendiente ? const Color(0xFFFFC107) : const Color(0xFF388E3C);
    final chipFg =
        esPendiente ? const Color(0xFF212121) : Colors.white;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Encabezado: número + chip estado ──────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pedido #${pedido.numeroPedido}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pedido.estado.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: chipFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _formatFecha(pedido.fechaHoraInicio),
              style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 12),
            // ── Ruta origen → destino ──────────────────────────
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Color(0xFF388E3C),
                ),
                const SizedBox(width: 4),
                Text(
                  pedido.departamentoOrigen,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF212121),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward,
                  size: 14,
                  color: Color(0xFF757575),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.location_on,
                  size: 16,
                  color: Color(0xFFD32F2F),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    pedido.departamentoDestino,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF212121),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            // ── Detalles ───────────────────────────────────────
            _FilaDetalle(
              icono: Icons.person_outline,
              label: 'Cliente',
              valor:
                  '${pedido.cliente.nombre} ${pedido.cliente.apellidos}',
            ),
            const SizedBox(height: 6),
            _FilaDetalle(
              icono: Icons.local_shipping_outlined,
              label: 'Repartidor',
              valor:
                  '${pedido.repartidor.nombre} ${pedido.repartidor.apellidos}',
            ),
            const SizedBox(height: 6),
            _FilaDetalle(
              icono: Icons.directions_car_outlined,
              label: 'Vehículo',
              valor:
                  '${pedido.vehiculo.placa} - ${pedido.vehiculo.marca} ${pedido.vehiculo.modelo}',
            ),
            const SizedBox(height: 6),
            _FilaDetalle(
              icono: Icons.inventory_2_outlined,
              label: 'Cajas',
              valor: '${pedido.numeroCajas}',
            ),
            // ── Botón completar (solo PENDIENTE) ───────────────
            if (onCompletar != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onCompletar,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text(
                    'Marcar como Completado',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF388E3C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Fila reutilizable: ícono + label + valor
class _FilaDetalle extends StatelessWidget {
  final IconData icono;
  final String label;
  final String valor;

  const _FilaDetalle({
    required this.icono,
    required this.label,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 15, color: const Color(0xFF757575)),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: Color(0xFF757575)),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF212121),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// FORMULARIO — crear nuevo pedido
// ══════════════════════════════════════════════════════════════════
class _FormularioPedidoScreen extends StatefulWidget {
  const _FormularioPedidoScreen();

  @override
  State<_FormularioPedidoScreen> createState() =>
      _FormularioPedidoScreenState();
}

class _FormularioPedidoScreenState extends State<_FormularioPedidoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _origenController = TextEditingController();
  final _destinoController = TextEditingController();
  final _cajasController = TextEditingController();
  bool _guardando = false;

  List<Cliente> _clientes = [];
  List<Repartidor> _repartidores = [];
  List<Vehiculo> _vehiculos = [];
  bool _cargandoOpciones = false;

  int? _clienteSeleccionado;
  int? _repartidorSeleccionado;
  String? _vehiculoSeleccionado;

  @override
  void initState() {
    super.initState();
    _cargarOpciones();
  }

  @override
  void dispose() {
    _origenController.dispose();
    _destinoController.dispose();
    _cajasController.dispose();
    super.dispose();
  }

  Future<void> _cargarOpciones() async {
    setState(() => _cargandoOpciones = true);
    try {
      final responses = await Future.wait([
        http.get(Uri.parse('$baseUrl/api/clientes')),
        http.get(Uri.parse('$baseUrl/api/repartidores')),
        http.get(Uri.parse('$baseUrl/api/vehiculos')),
      ]);
      if (!mounted) return;
      if (responses[0].statusCode == 200) {
        final data = jsonDecode(responses[0].body) as List;
        setState(
          () => _clientes =
              data.map((e) => Cliente.fromJson(e)).toList(),
        );
      }
      if (responses[1].statusCode == 200) {
        final data = jsonDecode(responses[1].body) as List;
        setState(
          () => _repartidores =
              data.map((e) => Repartidor.fromJson(e)).toList(),
        );
      }
      if (responses[2].statusCode == 200) {
        final data = jsonDecode(responses[2].body) as List;
        setState(
          () => _vehiculos =
              data.map((e) => Vehiculo.fromJson(e)).toList(),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al cargar opciones del servidor'),
            backgroundColor: Color(0xFFD32F2F),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _cargandoOpciones = false);
    }
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final body = {
      'departamentoOrigen': _origenController.text.trim(),
      'departamentoDestino': _destinoController.text.trim(),
      'numeroCajas': int.parse(_cajasController.text.trim()),
      'clienteId': _clienteSeleccionado!,
      'repartidorId': _repartidorSeleccionado!,
      'vehiculoPlaca': _vehiculoSeleccionado!,
    };

    try {
      debugPrint('[Pedidos] POST $baseUrl/api/pedidos  body: $body');
      final response = await http.post(
        Uri.parse('$baseUrl/api/pedidos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      debugPrint('[Pedidos] POST status: ${response.statusCode}');
      debugPrint('[Pedidos] POST body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pedido registrado correctamente'),
              backgroundColor: Color(0xFF388E3C),
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al registrar: ${response.statusCode}'),
              backgroundColor: const Color(0xFFD32F2F),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('[Pedidos] POST error: $e');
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

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF263238)),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  String? _req(String? v, String campo) =>
      (v == null || v.trim().isEmpty) ? 'Ingrese $campo' : null;

  String? _num(String? v, String campo) {
    if (v == null || v.trim().isEmpty) return 'Ingrese $campo';
    if (int.tryParse(v.trim()) == null) return '$campo debe ser numérico';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Nuevo Pedido',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ── Aviso de cajas ────────────────────────────────
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFC107)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: Color(0xFFF57F17),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Asegúrese de tener cajas disponibles en el almacén '
                        'antes de crear el pedido. El sistema retirará '
                        'automáticamente las cajas indicadas de la pila.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5D4037),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // ── Departamento origen ───────────────────────────
              TextFormField(
                controller: _origenController,
                decoration: _dec(
                  'Departamento Origen',
                  Icons.location_on_outlined,
                ),
                validator: (v) => _req(v, 'el departamento origen'),
              ),
              const SizedBox(height: 16),
              // ── Departamento destino ──────────────────────────
              TextFormField(
                controller: _destinoController,
                decoration: _dec(
                  'Departamento Destino',
                  Icons.location_searching,
                ),
                validator: (v) => _req(v, 'el departamento destino'),
              ),
              const SizedBox(height: 16),
              // ── Número de cajas ───────────────────────────────
              TextFormField(
                controller: _cajasController,
                keyboardType: TextInputType.number,
                decoration: _dec('Número de Cajas', Icons.inventory_2_outlined),
                validator: (v) => _num(v, 'número de cajas'),
              ),
              const SizedBox(height: 16),
              // ── Cliente ───────────────────────────────────────
              DropdownButtonFormField<int>(
                initialValue: _clienteSeleccionado,
                decoration: _dec('Cliente', Icons.person_outline),
                hint: Text(
                  _cargandoOpciones ? 'Cargando...' : 'Seleccionar cliente',
                  style: const TextStyle(color: Color(0xFF9E9E9E)),
                ),
                isExpanded: true,
                items: _clientes
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.dpi,
                        child: Text(
                          '${c.nombre} ${c.apellidos} (DPI: ${c.dpi})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _cargandoOpciones
                    ? null
                    : (v) => setState(() => _clienteSeleccionado = v),
                validator: (v) =>
                    v == null ? 'Seleccione un cliente' : null,
              ),
              const SizedBox(height: 16),
              // ── Repartidor ────────────────────────────────────
              DropdownButtonFormField<int>(
                initialValue: _repartidorSeleccionado,
                decoration: _dec('Repartidor', Icons.local_shipping_outlined),
                hint: Text(
                  _cargandoOpciones
                      ? 'Cargando...'
                      : 'Seleccionar repartidor',
                  style: const TextStyle(color: Color(0xFF9E9E9E)),
                ),
                isExpanded: true,
                items: _repartidores
                    .map(
                      (r) => DropdownMenuItem(
                        value: r.dpi,
                        child: Text(
                          '${r.nombre} ${r.apellidos} (DPI: ${r.dpi})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _cargandoOpciones
                    ? null
                    : (v) => setState(() => _repartidorSeleccionado = v),
                validator: (v) =>
                    v == null ? 'Seleccione un repartidor' : null,
              ),
              const SizedBox(height: 16),
              // ── Vehículo ──────────────────────────────────────
              DropdownButtonFormField<String>(
                initialValue: _vehiculoSeleccionado,
                decoration: _dec('Vehículo', Icons.directions_car_outlined),
                hint: Text(
                  _cargandoOpciones ? 'Cargando...' : 'Seleccionar vehículo',
                  style: const TextStyle(color: Color(0xFF9E9E9E)),
                ),
                isExpanded: true,
                items: _vehiculos
                    .map(
                      (v) => DropdownMenuItem(
                        value: v.placa,
                        child: Text(
                          '${v.placa} - ${v.marca} ${v.modelo}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _cargandoOpciones
                    ? null
                    : (v) => setState(() => _vehiculoSeleccionado = v),
                validator: (v) =>
                    v == null ? 'Seleccione un vehículo' : null,
              ),
              const SizedBox(height: 32),
              // ── Botón registrar ───────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _registrar,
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
                          'Registrar Pedido',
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
