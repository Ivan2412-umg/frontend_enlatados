import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/clientes_screen.dart';
import 'screens/repartidores_screen.dart';
import 'screens/vehiculos_screen.dart';
import 'screens/pedidos_screen.dart';
import 'screens/reportes_screen.dart';
import 'screens/almacen_screen.dart';

void main() {
  runApp(const EnlatadosApp());
}

class EnlatadosApp extends StatelessWidget {
  const EnlatadosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enlatados MG',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/clientes': (context) => const ClientesScreen(),
        '/repartidores': (context) => const RepartidoresScreen(),
        '/vehiculos': (context) => const VehiculosScreen(),
        '/pedidos': (context) => const PedidosScreen(),
        '/reportes': (context) => const ReportesScreen(),
        '/almacen': (context) => const AlmacenScreen(),
      },
    );
  }
}
