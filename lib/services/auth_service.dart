import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

/// Registro e inicio de sesión con Firebase Auth (correo y contraseña).
/// Los datos del perfil se guardan en `usuarios/{uid}` de Realtime Database.
class AuthService {
  AuthService._();
  static final instancia = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  /// Devuelve null si todo salió bien, o un mensaje de error.
  Future<String?> registrar(String nombre, String correo, String contrasena) =>
      _intentar(() async {
        final credencial = await _auth.createUserWithEmailAndPassword(
          email: correo.trim(),
          password: contrasena,
        );
        final uid = credencial.user!.uid;
        await FirebaseDatabase.instance.ref('usuarios/$uid').set({
          'nombre': nombre.trim(),
          'correo': correo.trim().toLowerCase(),
          'creado': ServerValue.timestamp,
        });
      });

  Future<String?> iniciarSesion(String correo, String contrasena) => _intentar(
    () => _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    ),
  );

  Future<void> cerrarSesion() => _auth.signOut();

  /// Nombre de usuario, actualizado en tiempo real.
  Stream<String> nombreDe(String uid) => FirebaseDatabase.instance
      .ref('usuarios/$uid/nombre')
      .onValue
      .map((e) => e.snapshot.value as String? ?? '');

  Future<String?> _intentar(Future<void> Function() accion) async {
    try {
      await accion();
      return null;
    } on FirebaseException catch (e) {
      return mensajeDeError(e.code);
    }
  }

  static String mensajeDeError(String codigo) => switch (codigo) {
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'Correo o contraseña incorrectos',
    'email-already-in-use' => 'Ya existe una cuenta con ese correo',
    'invalid-email' => 'Correo no válido',
    'weak-password' => 'La contraseña es muy débil',
    'too-many-requests' => 'Demasiados intentos. Prueba más tarde',
    'network-request-failed' => 'No hay conexión con Firebase',
    _ => 'No se pudo completar la operación ($codigo)',
  };
}
