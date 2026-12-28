import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/pelicula.dart';
import '../widgets/portada.dart';
import '../widgets/tarjeta_pelicula.dart';

/// Vista principal: carrusel (PageView) y filas por categoría (ListView).
class CatalogoScreen extends StatelessWidget {
  final List<Pelicula> peliculas;

  const CatalogoScreen({super.key, required this.peliculas});

  @override
  Widget build(BuildContext context) {
    void abrir(Pelicula p) =>
        Navigator.pushNamed(context, Rutas.detalle, arguments: p);

    // Una destacada por categoría: la mejor calificada.
    final porCategoria = {
      for (final c in categorias)
        c: peliculas.where((p) => p.categoria == c).toList(),
    }..removeWhere((_, lista) => lista.isEmpty);
    final destacadas = [
      for (final lista in porCategoria.values)
        lista.reduce((a, b) => a.calificacion >= b.calificacion ? a : b),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'CINEFLIX',
            style: TextStyle(
              color: CineApp.rojo,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),
        ),
        if (destacadas.isNotEmpty)
          _Carrusel(peliculas: destacadas, onTap: abrir),
        for (final MapEntry(:key, :value) in porCategoria.entries)
          _FilaCategoria(categoria: key, peliculas: value, onTap: abrir),
      ],
    );
  }
}

class _Carrusel extends StatefulWidget {
  final List<Pelicula> peliculas;
  final ValueChanged<Pelicula> onTap;

  const _Carrusel({required this.peliculas, required this.onTap});

  @override
  State<_Carrusel> createState() => _CarruselState();
}

class _CarruselState extends State<_Carrusel> {
  final _paginas = PageController(viewportFraction: 0.92);
  int _actual = 0;

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _paginas,
            itemCount: widget.peliculas.length,
            onPageChanged: (i) => setState(() => _actual = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _TarjetaDestacada(
                pelicula: widget.peliculas[i],
                onTap: () => widget.onTap(widget.peliculas[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.peliculas.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _actual ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _actual ? CineApp.rojo : Colors.white30,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Imagen, degradado y texto superpuestos con un Stack.
class _TarjetaDestacada extends StatelessWidget {
  final Pelicula pelicula;
  final VoidCallback onTap;

  const _TarjetaDestacada({required this.pelicula, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImagenPelicula(pelicula.fondo, radio: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pelicula.titulo,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  pelicula.descripcion,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaCategoria extends StatelessWidget {
  final String categoria;
  final List<Pelicula> peliculas;
  final ValueChanged<Pelicula> onTap;

  const _FilaCategoria({
    required this.categoria,
    required this.peliculas,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(
            categoria,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 282,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: peliculas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => TarjetaPelicula(
              pelicula: peliculas[i],
              onTap: () => onTap(peliculas[i]),
            ),
          ),
        ),
      ],
    );
  }
}
