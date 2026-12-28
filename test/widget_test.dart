import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:streaming_peliculas/main.dart';
import 'package:streaming_peliculas/models/pelicula.dart';
import 'package:streaming_peliculas/screens/bienvenida_screen.dart';
import 'package:streaming_peliculas/screens/buscar_screen.dart';
import 'package:streaming_peliculas/screens/catalogo_screen.dart';
import 'package:streaming_peliculas/widgets/subtitulos.dart';

List<Pelicula> leerCatalogo() {
  final datos =
      jsonDecode(File('firebase/peliculas.json').readAsStringSync()) as Map;
  return [
    for (final e in datos.entries)
      Pelicula.desdeMapa(e.key as String, e.value as Map),
  ];
}

void main() {
  final peliculas = leerCatalogo();

  test('Cada película del catálogo tiene sus imágenes y videos', () {
    expect(peliculas, hasLength(12));
    for (final p in peliculas) {
      expect(categorias, contains(p.categoria));
      for (final ruta in [
        p.portada,
        p.fondo,
        for (final v in p.videos.values) 'firebase/$v',
      ]) {
        expect(File(ruta).existsSync(), isTrue, reason: ruta);
      }
    }
  });

  test('Los subtítulos se reparten en la duración del video', () {
    final c = SubtitulosRepartidos([
      'a',
      'b',
      'c',
    ], const Duration(seconds: 36)).captions;
    expect(c.map((e) => e.start.inSeconds), [0, 12, 24]);
    expect(c.last.end, lessThan(const Duration(seconds: 36)));
  });

  testWidgets('Bienvenida → Login valida el formulario', (tester) async {
    await tester.pumpWidget(const CineApp(inicio: BienvenidaScreen()));
    expect(find.text('Registrarse'), findsOneWidget);
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'no-es-correo');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Correo no válido'), findsOneWidget);
    expect(find.text('Mínimo 6 caracteres'), findsOneWidget);
  });

  testWidgets('El catálogo muestra las categorías', (tester) async {
    tester.view.physicalSize = const Size(412, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CineApp(
        inicio: Scaffold(body: CatalogoScreen(peliculas: peliculas)),
      ),
    );
    for (final c in categorias) {
      expect(find.text(c), findsOneWidget);
    }
  });

  testWidgets('El buscador ignora las tildes', (tester) async {
    await tester.pumpWidget(
      CineApp(
        inicio: Scaffold(body: BuscarScreen(peliculas: peliculas)),
      ),
    );
    await tester.enterText(find.byType(TextField), 'orbita');
    await tester.pump();
    expect(find.byType(Hero), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No hay películas con ese título'), findsOneWidget);
  });
}
