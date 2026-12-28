import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Configuración de Firebase.
///
/// Estos valores son del proyecto de prueba "demo-cineflix", que solo existe
/// en los emuladores locales de Firebase: no son claves reales.
///
/// Para usar un proyecto real de la consola de Firebase, ejecutar
/// `flutterfire configure`: ese comando reemplaza este archivo y la app deja de
/// usar los emuladores automáticamente (ver `usarEmuladores` en main.dart).
abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return _con('1:123456789012:web:0123456789abcdef');
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => _con('1:123456789012:android:0123456789abcdef'),
      TargetPlatform.iOS => _con('1:123456789012:ios:0123456789abcdef'),
      _ => throw UnsupportedError('Plataforma no configurada en Firebase'),
    };
  }

  static FirebaseOptions _con(String appId) => FirebaseOptions(
    apiKey: 'clave-de-prueba',
    appId: appId,
    messagingSenderId: '123456789012',
    projectId: 'demo-cineflix',
    authDomain: 'demo-cineflix.firebaseapp.com',
    databaseURL: 'https://demo-cineflix-default-rtdb.firebaseio.com',
    storageBucket: 'demo-cineflix.appspot.com',
    iosBundleId: 'com.ejemplo.streamingPeliculas',
  );
}
