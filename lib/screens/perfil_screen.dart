import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../services/auth_service.dart';
import '../services/catalogo_service.dart';

/// Datos de la cuenta y cierre de sesión.
class PerfilScreen extends StatefulWidget {
  final User usuario;

  const PerfilScreen({super.key, required this.usuario});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final _nombre = AuthService.instancia.nombreDe(widget.usuario.uid);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String>(
      stream: _nombre,
      builder: (context, estado) {
        final nombre = estado.data ?? '';
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 48,
              backgroundColor: CineApp.rojo,
              child: Text(
                nombre.isEmpty ? '' : nombre[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Correo'),
                    subtitle: Text(widget.usuario.email ?? ''),
                  ),
                  ValueListenableBuilder(
                    valueListenable: CatalogoService.instancia.miLista,
                    builder: (_, lista, _) => ListTile(
                      leading: const Icon(Icons.bookmark_outline),
                      title: const Text('Películas en mi lista'),
                      trailing: Text(
                        '${lista.length}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
              onPressed: AuthService.instancia.cerrarSesion,
            ),
          ],
        );
      },
    );
  }
}
