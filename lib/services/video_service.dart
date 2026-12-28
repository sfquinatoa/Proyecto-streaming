import 'package:firebase_storage/firebase_storage.dart';

import '../models/pelicula.dart';

/// Obtiene de Firebase Storage la dirección para transmitir un video.
abstract final class VideoService {
  static Future<Uri> url(Pelicula pelicula, String calidad) async {
    final ruta = pelicula.videos[calidad]!;
    return Uri.parse(await FirebaseStorage.instance.ref(ruta).getDownloadURL());
  }
}
