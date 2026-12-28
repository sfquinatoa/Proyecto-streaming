import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/pelicula.dart';
import '../services/catalogo_service.dart';
import '../widgets/boton_mi_lista.dart';
import '../widgets/portada.dart';

/// Películas guardadas por el usuario, leídas de `listas/{uid}`.
class MiListaScreen extends StatelessWidget {
  final List<Pelicula> peliculas;

  const MiListaScreen({super.key, required this.peliculas});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Mi lista',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: CatalogoService.instancia.miLista,
            builder: (context, ids, _) {
              final guardadas = [
                for (final p in peliculas)
                  if (ids.contains(p.id)) p,
              ];
              if (guardadas.isEmpty) {
                return const Center(
                  child: Text('Todavía no has guardado películas'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: guardadas.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _Fila(pelicula: guardadas[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  final Pelicula pelicula;

  const _Fila({required this.pelicula});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Rutas.detalle, arguments: pelicula),
        child: Row(
          children: [
            SizedBox(
              width: 130,
              height: 84,
              child: ImagenPelicula(pelicula.fondo, radio: 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pelicula.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${pelicula.genero} · ${pelicula.anio}',
                    style: TextStyle(color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
            BotonMiLista(pelicula: pelicula),
          ],
        ),
      ),
    );
  }
}
