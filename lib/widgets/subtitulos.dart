import 'package:video_player/video_player.dart';

/// Reparte las líneas de subtítulos en partes iguales de la duración del
/// video, con una pausa breve entre una y otra.
class SubtitulosRepartidos extends ClosedCaptionFile {
  final List<String> lineas;
  final Duration duracion;

  SubtitulosRepartidos(this.lineas, this.duracion);

  @override
  late final List<Caption> captions = [
    for (var i = 0; i < lineas.length; i++)
      Caption(
        number: i + 1,
        start: duracion * (i / lineas.length),
        end: duracion * ((i + 0.9) / lineas.length),
        text: lineas[i],
      ),
  ];
}
