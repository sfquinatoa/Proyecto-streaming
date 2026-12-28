/// Categorías en el orden en que se muestran en el catálogo.
const categorias = ['Populares', 'Tendencias', 'Nuevas Llegadas'];

/// Película guardada en el nodo `peliculas/{id}` de Realtime Database.
class Pelicula {
  final String id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final String genero;
  final int anio;
  final String duracion;
  final double calificacion;
  final int orden;

  /// Calidad → ruta del archivo en Firebase Storage.
  /// Ejemplo: `{'720p': 'videos/faro/720p.mp4'}`.
  final Map<String, String> videos;

  /// Idioma → líneas de subtítulos repartidas a lo largo del video.
  final Map<String, List<String>> subtitulos;

  const Pelicula({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.genero,
    required this.anio,
    required this.duracion,
    required this.calificacion,
    required this.orden,
    required this.videos,
    required this.subtitulos,
  });

  /// Imagen vertical (tarjetas y cuadrículas).
  String get portada => 'assets/portadas/$id.jpg';

  /// Imagen horizontal (carrusel y detalle).
  String get fondo => 'assets/fondos/$id.jpg';

  factory Pelicula.desdeMapa(String id, Map<Object?, Object?> m) => Pelicula(
    id: id,
    titulo: m['titulo'] as String,
    descripcion: m['descripcion'] as String,
    categoria: m['categoria'] as String,
    genero: m['genero'] as String,
    anio: (m['anio'] as num).toInt(),
    duracion: m['duracion'] as String,
    calificacion: (m['calificacion'] as num).toDouble(),
    orden: (m['orden'] as num).toInt(),
    videos: Map<String, String>.from(m['videos'] as Map),
    subtitulos: {
      for (final e in (m['subtitulos'] as Map? ?? const {}).entries)
        e.key as String: List<String>.from(e.value as List),
    },
  );
}
