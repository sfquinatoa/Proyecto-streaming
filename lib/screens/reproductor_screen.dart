import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../main.dart';
import '../models/pelicula.dart';
import '../services/video_service.dart';
import '../widgets/subtitulos.dart';

const _velocidades = {'0.5x': 0.5, 'Normal': 1.0, '1.5x': 1.5, '2x': 2.0};
const _sinSubtitulos = 'Desactivados';

/// Reproductor que transmite el video desde Firebase Storage. Permite pausar,
/// adelantar, retroceder y ajustar volumen, subtítulos, calidad y velocidad.
class ReproductorScreen extends StatefulWidget {
  final Pelicula pelicula;

  const ReproductorScreen({super.key, required this.pelicula});

  @override
  State<ReproductorScreen> createState() => _ReproductorScreenState();
}

class _ReproductorScreenState extends State<ReproductorScreen> {
  VideoPlayerController? _controller;
  Timer? _ocultarTimer;
  bool _mostrarControles = true;
  bool _pantallaCompleta = false;
  String? _error;

  double _volumen = 1;
  double _volumenPrevio = 1;
  String _subtitulo = _sinSubtitulos;
  String _velocidad = 'Normal';
  late final List<String> _calidades = widget.pelicula.videos.keys.toList()
    ..sort((a, b) => _alto(b).compareTo(_alto(a)));
  late String _calidad = _calidades.first;

  /// '720p' → 720
  static int _alto(String calidad) => int.parse(calidad.replaceAll('p', ''));

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  /// Pide a Storage la dirección del video en la calidad elegida y lo abre en
  /// [posicion], para que cambiar de calidad no reinicie la película.
  Future<void> _cargar({
    Duration posicion = Duration.zero,
    bool reproducir = true,
  }) async {
    final calidad = _calidad;
    VideoPlayerController? nuevo;
    try {
      final url = await VideoService.url(widget.pelicula, calidad);
      nuevo = VideoPlayerController.networkUrl(url);
      await nuevo.initialize();
      // La pantalla se cerró o se eligió otra calidad mientras cargaba.
      if (!mounted || calidad != _calidad) {
        await nuevo.dispose();
        return;
      }
      nuevo.addListener(_alCambiar);
      setState(() => _controller = nuevo);
      await nuevo.setVolume(_volumen);
      await nuevo.setClosedCaptionFile(_archivoSubtitulos());
      await nuevo.seekTo(posicion);
      if (reproducir) {
        await nuevo.play();
        // Los navegadores solo aceptan la velocidad mientras se reproduce.
        await nuevo.setPlaybackSpeed(_velocidades[_velocidad]!);
        _programarOcultar();
      }
    } catch (_) {
      if (nuevo != null && nuevo != _controller) await nuevo.dispose();
      if (mounted && calidad == _calidad) {
        setState(() => _error = 'No se pudo cargar el video.');
      }
    }
  }

  void _alCambiar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ocultarTimer?.cancel();
    _controller?.dispose();
    if (_pantallaCompleta) _aplicarPantallaCompleta(false);
    super.dispose();
  }

  // ---- Acciones ----

  void _playPausa() {
    final c = _controller!;
    c.value.isPlaying ? c.pause() : c.play();
    _programarOcultar();
  }

  /// Adelanta (o retrocede, si es negativo) sin salirse del video.
  void _saltar(int segundos) {
    final v = _controller!.value;
    final destino = v.position + Duration(seconds: segundos);
    _controller!.seekTo(
      destino < Duration.zero
          ? Duration.zero
          : destino > v.duration
          ? v.duration
          : destino,
    );
    _programarOcultar();
  }

  void _cambiarVolumen(double v) {
    setState(() => _volumen = v);
    _controller?.setVolume(v);
    _programarOcultar();
  }

  void _silenciar() {
    if (_volumen > 0) {
      _volumenPrevio = _volumen;
      _cambiarVolumen(0);
    } else {
      _cambiarVolumen(_volumenPrevio);
    }
  }

  Future<ClosedCaptionFile>? _archivoSubtitulos() {
    final lineas = widget.pelicula.subtitulos[_subtitulo];
    final duracion = _controller?.value.duration;
    if (lineas == null || duracion == null) return null;
    return Future.value(SubtitulosRepartidos(lineas, duracion));
  }

  void _elegirSubtitulo(String opcion) {
    setState(() => _subtitulo = opcion);
    _controller?.setClosedCaptionFile(_archivoSubtitulos());
  }

  void _elegirVelocidad(String opcion) {
    setState(() => _velocidad = opcion);
    _controller?.setPlaybackSpeed(_velocidades[opcion]!);
  }

  void _elegirCalidad(String opcion) {
    if (opcion == _calidad) return;
    final anterior = _controller;
    final v = anterior?.value;
    setState(() {
      _calidad = opcion;
      _controller = null;
      _error = null;
    });
    anterior?.removeListener(_alCambiar);
    anterior?.dispose();
    _cargar(
      posicion: v?.position ?? Duration.zero,
      reproducir: v?.isPlaying ?? true,
    );
  }

  void _aplicarPantallaCompleta(bool activa) {
    SystemChrome.setEnabledSystemUIMode(
      activa ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
    SystemChrome.setPreferredOrientations(
      activa
          ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : [],
    );
  }

  void _alternarPantallaCompleta() {
    setState(() => _pantallaCompleta = !_pantallaCompleta);
    _aplicarPantallaCompleta(_pantallaCompleta);
  }

  void _alternarControles() {
    setState(() => _mostrarControles = !_mostrarControles);
    _programarOcultar();
  }

  /// Oculta los controles a los 4 s si el video se está reproduciendo.
  void _programarOcultar() {
    _ocultarTimer?.cancel();
    _ocultarTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && (_controller?.value.isPlaying ?? false)) {
        setState(() => _mostrarControles = false);
      }
    });
  }

  String _formato(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ---- Interfaz ----

  @override
  Widget build(BuildContext context) {
    final c = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _alternarControles,
          child: Stack(
            children: [
              Center(
                child: _error != null
                    ? Text(_error!, style: const TextStyle(color: Colors.white))
                    : c == null
                    ? const CircularProgressIndicator()
                    : AspectRatio(
                        aspectRatio: c.value.aspectRatio,
                        child: VideoPlayer(c),
                      ),
              ),
              AnimatedOpacity(
                opacity: _mostrarControles ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: IgnorePointer(
                  ignoring: !_mostrarControles,
                  child: _controles(c),
                ),
              ),
              // Encima del degradado de los controles, para que se lean bien.
              if (c != null && _subtitulo != _sinSubtitulos)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: _mostrarControles ? 104 : 24,
                  child: IgnorePointer(
                    child: ClosedCaption(
                      text: c.value.caption.text,
                      textStyle: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controles(VideoPlayerController? c) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black87, Colors.transparent, Colors.black87],
          stops: [0, 0.4, 1],
        ),
      ),
      child: Column(
        children: [
          _barraSuperior(),
          const Spacer(),
          if (c != null) _botonesCentrales(c.value.isPlaying),
          const Spacer(),
          if (c != null) _progreso(c),
          _barraInferior(),
        ],
      ),
    );
  }

  Widget _barraSuperior() => Row(
    children: [
      IconButton(
        tooltip: 'Volver',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      Expanded(
        child: Text(
          widget.pelicula.titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      _menu(
        icono: Icons.subtitles_outlined,
        titulo: 'Subtítulos',
        actual: _subtitulo,
        opciones: [_sinSubtitulos, ...widget.pelicula.subtitulos.keys],
        onSelected: _elegirSubtitulo,
      ),
      _menu(
        icono: Icons.high_quality_outlined,
        titulo: 'Calidad',
        actual: _calidad,
        opciones: _calidades,
        onSelected: _elegirCalidad,
      ),
      _menu(
        icono: Icons.speed,
        titulo: 'Velocidad',
        actual: _velocidad,
        opciones: _velocidades.keys,
        onSelected: _elegirVelocidad,
      ),
    ],
  );

  Widget _botonesCentrales(bool reproduciendo) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        iconSize: 44,
        tooltip: 'Retroceder 10 segundos',
        icon: const Icon(Icons.replay_10),
        onPressed: () => _saltar(-10),
      ),
      const SizedBox(width: 20),
      IconButton(
        iconSize: 72,
        tooltip: reproduciendo ? 'Pausar' : 'Reproducir',
        icon: Icon(
          reproduciendo ? Icons.pause_circle_filled : Icons.play_circle_filled,
        ),
        onPressed: _playPausa,
      ),
      const SizedBox(width: 20),
      IconButton(
        iconSize: 44,
        tooltip: 'Adelantar 10 segundos',
        icon: const Icon(Icons.forward_10),
        onPressed: () => _saltar(10),
      ),
    ],
  );

  Widget _progreso(VideoPlayerController c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Text(_formato(c.value.position)),
        const SizedBox(width: 8),
        Expanded(
          child: VideoProgressIndicator(
            c,
            allowScrubbing: true,
            padding: const EdgeInsets.symmetric(vertical: 10),
            colors: const VideoProgressColors(
              playedColor: CineApp.rojo,
              bufferedColor: Colors.white38,
              backgroundColor: Colors.white24,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(_formato(c.value.duration)),
      ],
    ),
  );

  Widget _barraInferior() => Row(
    children: [
      IconButton(
        tooltip: _volumen == 0 ? 'Activar sonido' : 'Silenciar',
        icon: Icon(
          _volumen == 0
              ? Icons.volume_off
              : _volumen < 0.5
              ? Icons.volume_down
              : Icons.volume_up,
        ),
        onPressed: _silenciar,
      ),
      SizedBox(
        width: 160,
        child: Slider(
          value: _volumen,
          onChanged: _cambiarVolumen,
          activeColor: Colors.white,
          inactiveColor: Colors.white30,
        ),
      ),
      const Spacer(),
      IconButton(
        tooltip: 'Pantalla completa',
        icon: Icon(
          _pantallaCompleta ? Icons.fullscreen_exit : Icons.fullscreen,
        ),
        onPressed: _alternarPantallaCompleta,
      ),
    ],
  );

  Widget _menu({
    required IconData icono,
    required String titulo,
    required String actual,
    required Iterable<String> opciones,
    required ValueChanged<String> onSelected,
  }) {
    return PopupMenuButton<String>(
      tooltip: titulo,
      icon: Icon(icono),
      onSelected: onSelected,
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            titulo,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        for (final o in opciones)
          CheckedPopupMenuItem<String>(
            value: o,
            checked: o == actual,
            child: Text(o),
          ),
      ],
    );
  }
}
