import 'package:flutter/material.dart';
import 'package:offery/components/logout_button.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bienvenido al Dashboard',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Usuario'),
                subtitle: const Text('Información del usuario'),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.analytics),
                title: const Text('Estadísticas'),
                subtitle: const Text('Resumen de actividad'),
              ),
            ),
            const SizedBox(height: 32),
            LogoutButton(),
          ],
        ),
      ),
    );
  }
}
