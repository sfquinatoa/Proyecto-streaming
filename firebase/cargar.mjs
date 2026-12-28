// Carga el catálogo y los videos en los emuladores locales de Firebase.
// Uso (con los emuladores encendidos):  node firebase/cargar.mjs
import { readFile, readdir } from 'node:fs/promises';

const PROYECTO = 'demo-cineflix';
const aqui = new URL('./', import.meta.url);
// "owner" es la credencial de administrador que aceptan solo los emuladores.
const admin = { Authorization: 'Bearer owner' };

async function enviar(url, opciones) {
  const r = await fetch(url, opciones);
  if (!r.ok) throw new Error(`${r.status} en ${url}: ${await r.text()}`);
}

await enviar(
  `http://127.0.0.1:9000/peliculas.json?ns=${PROYECTO}-default-rtdb`,
  { method: 'PUT', headers: admin, body: await readFile(new URL('peliculas.json', aqui)) },
);
console.log('Realtime Database: catálogo cargado');

const videos = new URL('videos/', aqui);
for (const pelicula of await readdir(videos)) {
  for (const archivo of await readdir(new URL(`${pelicula}/`, videos))) {
    const ruta = `videos/${pelicula}/${archivo}`;
    await enviar(
      `http://127.0.0.1:9199/upload/storage/v1/b/${PROYECTO}.appspot.com/o` +
        `?uploadType=media&name=${encodeURIComponent(ruta)}`,
      {
        method: 'POST',
        headers: { ...admin, 'Content-Type': 'video/mp4' },
        body: await readFile(new URL(ruta, aqui)),
      },
    );
    console.log(`Storage: ${ruta}`);
  }
}
