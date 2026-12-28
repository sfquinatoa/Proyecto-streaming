import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/pelicula.dart';
import '../widgets/boton_mi_lista.dart';
import '../widgets/portada.dart';

/// Detalle de la película (se abre al hacer clic en el catálogo).
class DetalleScreen extends StatelessWidget {
  final Pelicula pelicula;

  const DetalleScreen({super.key, required this.pelicula});

  @override
  Widget build(BuildContext context) {
    final gris = TextStyle(color: Colors.grey.shade400);

    return Scaffold(
      appBar: AppBar(
        title: Text(pelicula.titulo),
        actions: [BotonMiLista(pelicula: pelicula)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SizedBox(
                height: 230,
                child: Stack(
                  children: [
                    // Fondo horizontal oscurecido
                    Positioned.fill(
                      bottom: 40,
                      child: ImagenPelicula(pelicula.fondo, radio: 16),
                    ),
                    Positioned.fill(
                      bottom: 40,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    // Portada superpuesta
                    Positioned(
                      left: 16,
                      bottom: 0,
                      width: 120,
                      height: 180,
                      child: Hero(
                        tag: 'portada-${pelicula.id}',
                        child: ImagenPelicula(pelicula.portada),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                pelicula.titulo,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${pelicula.anio}', style: gris),
                  Text(pelicula.duracion, style: gris),
                  Chip(
                    label: Text(pelicula.genero),
                    visualDensity: VisualDensity.compact,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(pelicula.calificacion.toStringAsFixed(1)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                pelicula.descripcion,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    'Reproducir',
                    style: TextStyle(fontSize: 16),
                  ),
                  // Catálogo → Detalle → Reproductor
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Rutas.reproductor,
                    arguments: pelicula,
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
