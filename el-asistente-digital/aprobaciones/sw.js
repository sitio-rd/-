// Aprobaciones PWA v2 (2026-12-14): red primero de verdad.
// Jason reporto que en la app de inicio no se actualizaban las imagenes
// y en el navegador si. Causas: GitHub Pages manda Cache-Control
// max-age=600 y la app instalada (iOS) no recarga al reabrirse.
// Aqui: HTML/manifiesto/datos/imagenes siempre de red sin cache HTTP,
// nada de Drive/Supabase se guarda, y al activar se borran cachés viejas.
const VERSION = 'aprobaciones-v2-20261214';
const CACHE = VERSION;

self.addEventListener('install', (e) => {
  self.skipWaiting();
});

self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    const nombres = await caches.keys();
    await Promise.all(nombres.filter((n) => n !== CACHE).map((n) => caches.delete(n)));
    await self.clients.claim();
  })());
});

self.addEventListener('message', (e) => {
  if (e.data === 'SKIP_WAITING') self.skipWaiting();
});

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return; // RPC de Supabase (POST): directo a red

  const url = new URL(req.url);
  const mismoOrigen = url.origin === self.location.origin;
  const esNavegacion = req.mode === 'navigate' || req.destination === 'document';
  const esImagen = req.destination === 'image';
  const esVideo = req.destination === 'video' || req.destination === 'audio';

  // Video/audio: sin interceptar (rangos y streaming intactos).
  if (esVideo) return;

  // Imagenes (Drive/Supabase/logo): siempre red, sin cache HTTP ni Cache Storage.
  if (esImagen) {
    e.respondWith(fetch(req, { cache: 'no-store' }).catch(() => fetch(req)));
    return;
  }

  // HTML, manifiesto y resto del mismo origen: red primero sin cache HTTP
  // (GitHub Pages cachea 600 s); copia en cache solo como respaldo sin red.
  if (mismoOrigen) {
    e.respondWith((async () => {
      try {
        const resp = await fetch(req, { cache: 'no-store' });
        if (resp && resp.ok && (esNavegacion || url.pathname.endsWith('.json'))) {
          const cache = await caches.open(CACHE);
          cache.put(req, resp.clone()).catch(() => {});
        }
        return resp;
      } catch (err) {
        const guardada = await caches.match(req, { ignoreSearch: esNavegacion });
        if (guardada) return guardada;
        throw err;
      }
    })());
    return;
  }

  // Otro origen (Clarity, etc.): red sin guardar nada.
  e.respondWith(fetch(req, { cache: 'no-store' }).catch(() => fetch(req)));
});
