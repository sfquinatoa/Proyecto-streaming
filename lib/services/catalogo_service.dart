import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/pelicula.dart';

/// Lee el catálogo y la lista personal desde Realtime Database.
/// Las pantallas escuchan estos ValueNotifier y se redibujan con cada cambio.
class CatalogoService {
  CatalogoService._();
  static final instancia = CatalogoService._();

  /// null mientras se carga.
  final peliculas = ValueNotifier<List<Pelicula>?>(null);

  /// Ids de las películas guardadas por el usuario en "Mi lista".
  final miLista = ValueNotifier<Set<String>>({});

  final error = ValueNotifier<String?>(null);

  final _escuchas = <StreamSubscription<DatabaseEvent>>[];
  String? _uid;

  DatabaseReference _ref(String ruta) => FirebaseDatabase.instance.ref(ruta);

  void conectar(String uid) {
    desconectar();
    _uid = uid;
    peliculas.value = null;
    miLista.value = {};
    error.value = null;
    void alFallar(Object e) =>
        error.value = 'No se pudo leer el catálogo de Firebase.';

    _escuchas.add(
      _ref('peliculas').onValue.listen((evento) {
        final datos = evento.snapshot.value as Map? ?? const {};
        peliculas.value = [
          for (final e in datos.entries)
            Pelicula.desdeMapa(e.key as String, e.value as Map),
        ]..sort((a, b) => a.orden.compareTo(b.orden));
      }, onError: alFallar),
    );
    _escuchas.add(
      _ref('listas/$uid').onValue.listen((evento) {
        final datos = evento.snapshot.value as Map? ?? const {};
        miLista.value = {for (final id in datos.keys) id as String};
      }, onError: alFallar),
    );
  }

  void desconectar() {
    for (final e in _escuchas) {
      e.cancel();
    }
    _escuchas.clear();
    _uid = null;
  }

  /// Agrega la película a `listas/{uid}` o la quita si ya estaba.
  Future<void> alternarEnMiLista(Pelicula p) {
    final ref = _ref('listas/$_uid/${p.id}');
    return miLista.value.contains(p.id)
        ? ref.remove()
        : ref.set(ServerValue.timestamp);
  }
}
