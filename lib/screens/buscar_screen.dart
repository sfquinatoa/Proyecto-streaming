import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/pelicula.dart';
import '../widgets/portada.dart';

/// Buscador por título y género, con los resultados en una cuadrícula.
class BuscarScreen extends StatefulWidget {
  final List<Pelicula> peliculas;

  const BuscarScreen({super.key, required this.peliculas});

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen> {
  String _texto = '';
  String? _genero; // null = todos

  @override
  Widget build(BuildContext context) {
    final generos = {for (final p in widget.peliculas) p.genero}.toList()
      ..sort();
    final buscado = sinTildes(_texto.trim());
    final resultados = [
      for (final p in widget.peliculas)
        if ((_genero == null || p.genero == _genero) &&
            sinTildes(p.titulo).contains(buscado))
          p,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _texto = v),
            decoration: const InputDecoration(
              hintText: 'Buscar por título',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _filtro('Todos', null),
              for (final g in generos) _filtro(g, g),
            ],
          ),
        ),
        Expanded(
          child: resultados.isEmpty
              ? const Center(child: Text('No hay películas con ese título'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2 / 3,
                  ),
                  itemCount: resultados.length,
                  itemBuilder: (context, i) => GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      Rutas.detalle,
                      arguments: resultados[i],
                    ),
                    child: Hero(
                      tag: 'portada-${resultados[i].id}',
                      child: ImagenPelicula(resultados[i].portada),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _filtro(String texto, String? genero) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ChoiceChip(
      label: Text(texto),
      selected: _genero == genero,
      onSelected: (_) => setState(() => _genero = genero),
    ),
  );
}

/// Pasa a minúsculas y quita tildes para que "orbita" encuentre "Órbita".
String sinTildes(String s) {
  const de = 'áéíóúü', a = 'aeiouu';
  return s.toLowerCase().split('').map((c) {
    final i = de.indexOf(c);
    return i < 0 ? c : a[i];
  }).join();
}
