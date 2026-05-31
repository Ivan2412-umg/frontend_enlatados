import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _nombreUsuario = '';
  String _inicialesUsuario = '';

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  // Carga el nombre del usuario guardado en SharedPreferences
  Future<void> _cargarUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final nombre = prefs.getString('usuario_nombre') ?? '';
    setState(() {
      _nombreUsuario = nombre;
      _inicialesUsuario = _obtenerIniciales(nombre);
    });
  }

  // Extrae primera letra del nombre y del apellido
  String _obtenerIniciales(String nombre) {
    if (nombre.isEmpty) return 'U';
    final partes = nombre.trim().split(' ');
    if (partes.length >= 2) {
      return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    }
    return partes[0][0].toUpperCase();
  }

  // Limpia sesión y regresa al login
  Future<void> _cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF263238),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {},
        ),
        title: const Text(
          'Enlatados MG',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Avatar circular con iniciales del usuario
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFFFC107),
              radius: 18,
              child: Text(
                _inicialesUsuario,
                style: const TextStyle(
                  color: Color(0xFF263238),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          // Botón cerrar sesión
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Tarjeta de bienvenida
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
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
                      'Bienvenido',
                      style: TextStyle(
                        color: Color(0xFFFFC107),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _nombreUsuario.isEmpty ? 'Usuario' : _nombreUsuario,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Panel de Control Principal',
                      style: TextStyle(
                        color: Color(0xFFB0BEC5),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Grid 2 columnas con las 6 tarjetas de navegación
            GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildNavCard(
                  context,
                  titulo: 'Clientes',
                  icono: Icons.people_outline,
                  color: const Color(0xFF4CAF50),
                  ruta: '/clientes',
                ),
                _buildNavCard(
                  context,
                  titulo: 'Repartidores',
                  icono: Icons.local_shipping_outlined,
                  color: const Color(0xFF2196F3),
                  ruta: '/repartidores',
                ),
                _buildNavCard(
                  context,
                  titulo: 'Vehículos',
                  icono: Icons.directions_car_outlined,
                  color: const Color(0xFFFF9800),
                  ruta: '/vehiculos',
                ),
                _buildNavCard(
                  context,
                  titulo: 'Pedidos',
                  icono: Icons.inventory_2_outlined,
                  color: const Color(0xFF9C27B0),
                  ruta: '/pedidos',
                ),
                _buildNavCard(
                  context,
                  titulo: 'Almacén',
                  icono: Icons.warehouse_outlined,
                  color: const Color(0xFF00BCD4),
                  ruta: '/almacen',
                ),
                _buildNavCard(
                  context,
                  titulo: 'Reportes',
                  icono: Icons.bar_chart_outlined,
                  color: const Color(0xFFF44336),
                  ruta: '/reportes',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavCard(
    BuildContext context, {
    required String titulo,
    required IconData icono,
    required Color color,
    required String ruta,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.grey.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, ruta),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: const TextStyle(
                color: Color(0xFF212121),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
