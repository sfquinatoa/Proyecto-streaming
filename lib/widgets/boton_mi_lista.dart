import 'package:material_ui/material_ui.dart';

import '../models/pelicula.dart';
import '../services/catalogo_service.dart';

/// Agrega o quita una película de "Mi lista" en Realtime Database.
class BotonMiLista extends StatelessWidget {
  final Pelicula pelicula;

  const BotonMiLista({super.key, required this.pelicula});

  Future<void> _alternar(BuildContext context) async {
    final mensajes = ScaffoldMessenger.of(context);
    try {
      await CatalogoService.instancia.alternarEnMiLista(pelicula);
    } catch (_) {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar tu lista')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: CatalogoService.instancia.miLista,
      builder: (context, lista, _) {
        final guardada = lista.contains(pelicula.id);
        return IconButton(
          tooltip: guardada ? 'Quitar de mi lista' : 'Agregar a mi lista',
          icon: Icon(
            guardada ? Icons.bookmark : Icons.bookmark_add_outlined,
            color: guardada ? Colors.amber : null,
          ),
          onPressed: () => _alternar(context),
        );
      },
    );
  }
}
