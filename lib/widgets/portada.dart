import 'package:material_ui/material_ui.dart';

/// Imagen con esquinas redondeadas que llena su contenedor sin deformarse.
class ImagenPelicula extends StatelessWidget {
  final String ruta;
  final double radio;

  const ImagenPelicula(this.ruta, {super.key, this.radio = 12});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radio),
      child: Image.asset(
        ruta,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: Color(0xFF1E1E22),
          child: Center(child: Icon(Icons.movie, size: 40)),
        ),
      ),
    );
  }
}
