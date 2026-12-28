import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/pelicula.dart';
import '../services/catalogo_service.dart';
import 'buscar_screen.dart';
import 'catalogo_screen.dart';
import 'mi_lista_screen.dart';
import 'perfil_screen.dart';

/// Contenedor principal: carga los datos de Firebase y cambia de vista con la
/// barra de navegación inferior.
class InicioScreen extends StatefulWidget {
  final User usuario;

  const InicioScreen({super.key, required this.usuario});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final _catalogo = CatalogoService.instancia;
  int _vista = 0;

  @override
  void initState() {
    super.initState();
    _catalogo.conectar(widget.usuario.uid);
  }

  @override
  void dispose() {
    _catalogo.desconectar();
    super.dispose();
  }

  Widget _contenido(List<Pelicula> peliculas) => switch (_vista) {
    0 => CatalogoScreen(peliculas: peliculas),
    1 => BuscarScreen(peliculas: peliculas),
    2 => MiListaScreen(peliculas: peliculas),
    _ => PerfilScreen(usuario: widget.usuario),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_catalogo.peliculas, _catalogo.error]),
          builder: (context, _) {
            final error = _catalogo.error.value;
            final peliculas = _catalogo.peliculas.value;
            // El perfil no depende del catálogo.
            if (_vista != 3) {
              if (error != null) return Center(child: Text(error));
              if (peliculas == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (peliculas.isEmpty) {
                return const Center(child: Text('El catálogo está vacío'));
              }
            }
            return _contenido(peliculas ?? const []);
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _vista,
        onDestinationSelected: (i) => setState(() => _vista = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Buscar'),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Mi lista',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
