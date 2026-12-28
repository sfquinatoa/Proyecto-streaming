# CineFlix

App de streaming de películas hecha con Flutter y Firebase (Talleres 1 y 2).

- **Firebase Auth:** registro e inicio de sesión con correo y contraseña.
- **Realtime Database:** catálogo, perfil del usuario y "Mi lista".
- **Firebase Storage:** 12 videos en dos calidades (720p y 360p).

Las películas, portadas y videos son originales, creados para este proyecto.

## Ejecutar con los emuladores de Firebase

No hace falta una cuenta de Firebase. Se necesita Flutter 3.50 o superior,
Node.js, Firebase CLI (`npm install -g firebase-tools`) y Java 25 o superior.

> En Windows, coloca el proyecto en una ruta corta, como `C:\proyectos`.

1. Encender los emuladores y dejar abierta la terminal:

   ```
   firebase emulators:start --project demo-cineflix
   ```

2. En otra terminal, cargar el catálogo y los videos:

   ```
   node firebase/cargar.mjs
   ```

3. Abrir un emulador de Android y ejecutar la app (o `-d chrome` para la web):

   ```
   flutter run
   ```

4. Crear una cuenta con el botón **Registrarse**.

Los datos se ven en http://127.0.0.1:4000 y se borran al apagar los emuladores.
Para usar la app en un teléfono físico, conviene conectar un proyecto real.

## Usar un proyecto real de Firebase

1. En https://console.firebase.google.com crear un proyecto.
2. En **Authentication**, habilitar *Correo electrónico/contraseña*.
3. Crear la **Realtime Database** en modo bloqueado.
4. Activar **Storage** (Google exige el plan Blaze, con tarjeta registrada).
5. Conectar la app. Este comando reemplaza `lib/firebase_options.dart` y desde
   ese momento la app deja de usar los emuladores:

   ```
   flutterfire configure --project=ID_DEL_PROYECTO
   ```

6. Publicar las reglas y cargar el catálogo:

   ```
   firebase deploy --only database,storage --project ID_DEL_PROYECTO
   firebase database:set /peliculas firebase/peliculas.json --project ID_DEL_PROYECTO
   ```

7. En la consola de Storage, subir la carpeta `firebase/videos` a la raíz, de
   modo que quede `videos/faro/720p.mp4`, etc.

## Estructura

| Carpeta | Contenido |
| --- | --- |
| `lib/models` | Clase `Pelicula` |
| `lib/services` | Conexión con Auth, Database y Storage |
| `lib/screens` | Bienvenida, login, registro, catálogo, búsqueda, lista, perfil, detalle y reproductor |
| `lib/widgets` | Widgets reutilizables |
| `assets` | Portadas (verticales) y fondos (horizontales) |
| `firebase` | Reglas de seguridad, catálogo, videos y script de carga |
| `test` | Pruebas: `flutter test` |
