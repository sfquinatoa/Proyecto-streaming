import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'models/pelicula.dart';
import 'screens/bienvenida_screen.dart';
import 'screens/detalle_screen.dart';
import 'screens/inicio_screen.dart';
import 'screens/login_screen.dart';
import 'screens/registro_screen.dart';
import 'screens/reproductor_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (usarEmuladores) await _conectarEmuladores();
  runApp(const CineApp());
}

/// Los proyectos cuyo id empieza con "demo-" solo existen en los emuladores.
bool get usarEmuladores => Firebase.app().options.projectId.startsWith('demo-');

/// En el emulador de Android, los paquetes de Firebase cambian "localhost"
/// por 10.0.2.2, que es la dirección de la computadora.
Future<void> _conectarEmuladores() async {
  const host = 'localhost';
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseDatabase.instance.useDatabaseEmulator(host, 9000);
  await FirebaseStorage.instance.useStorageEmulator(host, 9199);
}

/// Rutas con nombre de la app.
abstract final class Rutas {
  static const login = '/login';
  static const registro = '/registro';
  static const detalle = '/detalle';
  static const reproductor = '/reproductor';
}

class CineApp extends StatelessWidget {
  /// Primera pantalla. Se puede cambiar en las pruebas.
  final Widget inicio;

  const CineApp({super.key, this.inicio = const PuertaSesion()});

  static const rojo = Color(0xFFE50914);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineFlix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0E10),
        colorScheme: ColorScheme.fromSeed(
          seedColor: rojo,
          brightness: Brightness.dark,
          primary: rojo,
          onPrimary: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E0E10),
          elevation: 0,
        ),
        // Texto más claro que el rojo de marca para que se lea sobre negro.
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF8A80)),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E1E22),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: inicio,
      routes: {
        Rutas.login: (_) => const LoginScreen(),
        Rutas.registro: (_) => const RegistroScreen(),
      },
      // Rutas que reciben una película como argumento.
      onGenerateRoute: (settings) {
        final pelicula = settings.arguments;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => switch ((settings.name, pelicula)) {
            (Rutas.detalle, final Pelicula p) => DetalleScreen(pelicula: p),
            (Rutas.reproductor, final Pelicula p) => ReproductorScreen(
              pelicula: p,
            ),
            // Sin película (por ejemplo, al recargar la web) vuelve al inicio.
            _ => inicio,
          },
        );
      },
    );
  }
}

/// Muestra la bienvenida o el catálogo según haya o no una sesión abierta en
/// Firebase Auth. La sesión se conserva al cerrar la app.
class PuertaSesion extends StatefulWidget {
  const PuertaSesion({super.key});

  @override
  State<PuertaSesion> createState() => _PuertaSesionState();
}

class _PuertaSesionState extends State<PuertaSesion> {
  final _sesion = AuthService.instancia.cambiosDeSesion;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _sesion,
      builder: (context, estado) {
        if (estado.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final usuario = estado.data;
        return usuario == null
            ? const BienvenidaScreen()
            : InicioScreen(key: ValueKey(usuario.uid), usuario: usuario);
      },
    );
  }
}
