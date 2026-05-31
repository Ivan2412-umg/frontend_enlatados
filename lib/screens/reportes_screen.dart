import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

// ──────────────────────────────────────────────────────────────────
// Configuración de cada tarjeta de reporte
// ──────────────────────────────────────────────────────────────────
class _ReporteConfig {
  final String nombre;
  final String subtitulo;
  final IconData icono;
  final Color color;
  final String endpoint;

  const _ReporteConfig({
    required this.nombre,
    required this.subtitulo,
    required this.icono,
    required this.color,
    required this.endpoint,
  });
}

// ══════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — grid de reportes
// ══════════════════════════════════════════════════════════════════
class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  // Índice de la tarjeta que está cargando (-1 = ninguna)
  int? _cargandoIndex;

  static const List<_ReporteConfig> _reportes = [
    _ReporteConfig(
      nombre: 'Clientes',
      subtitulo: 'Árbol AVL',
      icono: Icons.people_outline,
      color: Color(0xFF4CAF50),
      endpoint: '/api/clientes',
    ),
    _ReporteConfig(
      nombre: 'Repartidores',
      subtitulo: 'Cola FIFO',
      icono: Icons.local_shipping_outlined,
      color: Color(0xFF2196F3),
      endpoint: '/api/repartidores',
    ),
    _ReporteConfig(
      nombre: 'Vehículos',
      subtitulo: 'Cola FIFO',
      icono: Icons.directions_car_outlined,
      color: Color(0xFFFF9800),
      endpoint: '/api/vehiculos',
    ),
    _ReporteConfig(
      nombre: 'Pedidos',
      subtitulo: 'Lista enlazada',
      icono: Icons.inventory_2_outlined,
      color: Color(0xFF9C27B0),
      endpoint: '/api/pedidos',
    ),
    _ReporteConfig(
      nombre: 'Almacén',
      subtitulo: 'Pila LIFO',
      icono: Icons.warehouse_outlined,
      color: Color(0xFF00BCD4),
      endpoint: '/api/almacen/cajas',
    ),
    _ReporteConfig(
      nombre: 'Usuarios',
      subtitulo: 'Lista enlazada',
      icono: Icons.manage_accounts_outlined,
      color: Color(0xFFF44336),
      endpoint: '/api/usuarios',
    ),
  ];

  // Llama al endpoint y muestra el BottomSheet con los datos obtenidos
  Future<void> _abrirReporte(int index) async {
    final config = _reportes[index];
    setState(() => _cargandoIndex = index);

    // Usuarios no tiene endpoint de lista — panel informativo sin HTTP call
    if (config.nombre == 'Usuarios') {
      setState(() => _cargandoIndex = null);
      if (!mounted) return;
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => _UsuariosInfoSheet(config: config),
      );
      return;
    }

    try {
      final url = '$baseUrl${config.endpoint}';
      debugPrint('[Reportes] GET $url');
      final response = await http.get(Uri.parse(url));
      debugPrint('[Reportes] ${config.nombre} status: ${response.statusCode}');
      debugPrint('[Reportes] ${config.nombre} body: ${response.body}');
      if (!mounted) return;
      setState(() => _cargandoIndex = null);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> datos = decoded is List ? decoded : [decoded];
        if (mounted) {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => _ReporteBottomSheet(
              config: config,
              datos: datos,
            ),
          );
        }
      } else {
        _mostrarError(
          'Error al cargar ${config.nombre}: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('[Reportes] error: $e');
      if (mounted) {
        setState(() => _cargandoIndex = null);
        _mostrarError('Sin conexión con el servidor');
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Reportes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Tarjeta de encabezado ──────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF263238),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estructuras de Datos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Selecciona un reporte para visualizar',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // ── Grid 2 columnas ────────────────────────────────
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemCount: _reportes.length,
              itemBuilder: (context, index) {
                final config = _reportes[index];
                final cargando = _cargandoIndex == index;
                return _TarjetaReporte(
                  config: config,
                  cargando: cargando,
                  // Deshabilita todas las tarjetas mientras alguna carga
                  onTap: _cargandoIndex != null
                      ? null
                      : () => _abrirReporte(index),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// Tarjeta individual de reporte
// ──────────────────────────────────────────────────────────────────
class _TarjetaReporte extends StatelessWidget {
  final _ReporteConfig config;
  final bool cargando;
  final VoidCallback? onTap;

  const _TarjetaReporte({
    required this.config,
    required this.cargando,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (cargando)
                // Indicador de carga mientras se obtienen los datos
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    color: config.color,
                    strokeWidth: 3,
                  ),
                )
              else ...[
                // Contenedor del ícono
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: config.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(config.icono, color: config.color, size: 28),
                ),
                const SizedBox(height: 8),
                Text(
                  config.nombre,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF212121),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  config.subtitulo,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF757575),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// BottomSheet con los datos del reporte
// ──────────────────────────────────────────────────────────────────
class _ReporteBottomSheet extends StatelessWidget {
  final _ReporteConfig config;
  final List<dynamic> datos;

  const _ReporteBottomSheet({
    required this.config,
    required this.datos,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Barra de arrastre
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Encabezado del BottomSheet
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: config.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        config.icono,
                        color: config.color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            config.nombre,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF212121),
                            ),
                          ),
                          Text(
                            '${config.subtitulo}  •  ${datos.length} registros',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Botón cerrar en la esquina superior derecha
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF757575)),
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Cerrar',
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Lista de registros
              Expanded(
                child: datos.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay datos registrados',
                          style: TextStyle(
                            color: Color(0xFF757575),
                            fontSize: 15,
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: datos.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          return _ItemReporte(
                            numero: index + 1,
                            item: datos[index],
                            color: config.color,
                            seccion: config.nombre,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// Tarjeta de un registro individual dentro del BottomSheet
// ──────────────────────────────────────────────────────────────────
class _ItemReporte extends StatelessWidget {
  final int numero;
  final dynamic item;
  final Color color;
  final String seccion;

  const _ItemReporte({
    required this.numero,
    required this.item,
    required this.color,
    required this.seccion,
  });

  // Devuelve solo los campos relevantes según la sección
  Map<String, dynamic> _filtrarCampos(Map<String, dynamic> todos) {
    switch (seccion) {
      case 'Usuarios':
        return {
          for (final k in ['id', 'nombre', 'apellidos', 'apellido'])
            if (todos.containsKey(k)) k: todos[k],
        };
      case 'Almacén':
        return {
          for (final k in ['correlativo', 'id', 'fechaIngreso', 'fecha_ingreso'])
            if (todos.containsKey(k)) k: todos[k],
        };
      default:
        // Para el resto filtrar objetos anidados (mostrar solo valores primitivos)
        return {
          for (final e in todos.entries)
            if (e.value == null || e.value is! Map) e.key: e.value,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> todos = item is Map<String, dynamic>
        ? item as Map<String, dynamic>
        : {'valor': item.toString()};

    final campos = _filtrarCampos(todos);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Número de registro
          Text(
            '#$numero',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          // Campos clave: valor
          if (campos.isEmpty)
            const Text(
              'Sin datos',
              style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
            )
          else
            ...campos.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        '${entry.key}:',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF757575),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value?.toString() ?? '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF212121),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// Panel informativo de Usuarios (sin endpoint de lista)
// ──────────────────────────────────────────────────────────────────
class _UsuariosInfoSheet extends StatelessWidget {
  final _ReporteConfig config;

  const _UsuariosInfoSheet({required this.config});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      maxChildSize: 0.75,
      minChildSize: 0.35,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Barra de arrastre
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Encabezado (mismo estilo que _ReporteBottomSheet)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: config.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(config.icono, color: config.color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            config.nombre,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF212121),
                            ),
                          ),
                          Text(
                            config.subtitulo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF757575)),
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Cerrar',
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Contenido informativo
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 32,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECEFF1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.people_outline,
                          size: 56,
                          color: Color(0xFF263238),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Los usuarios se gestionan mediante carga CSV.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF212121),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Use la pantalla de Login para cargar usuarios.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
