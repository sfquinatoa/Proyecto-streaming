import 'package:material_ui/material_ui.dart';

import '../models/pelicula.dart';
import 'portada.dart';

/// Tarjeta del catálogo: portada, título y descripción corta.
class TarjetaPelicula extends StatelessWidget {
  final Pelicula pelicula;
  final VoidCallback onTap;

  const TarjetaPelicula({
    super.key,
    required this.pelicula,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'portada-${pelicula.id}',
                child: ImagenPelicula(pelicula.portada),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pelicula.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              pelicula.descripcion,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}
