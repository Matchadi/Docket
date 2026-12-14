
const CACHE_NAME = 'docket-offline-v1';

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const response = await fetch('precache_manifest.json');
      const manifest = await response.json();

      const files = manifest.entries.map((entry) =>
        new URL(entry.url, self.registration.scope).href
      );

      files.push(
        new URL('precache_manifest.json', self.registration.scope).href
      );

      // Remove duplicate URLs before caching.
      const uniqueFiles = [...new Set(files)];

      const cache = await caches.open(CACHE_NAME);
      await cache.addAll(uniqueFiles);

      await self.skipWaiting();
    })()
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();

      await Promise.all(
        keys
          .filter(
            (key) =>
              key.startsWith('docket-offline-') &&
              key !== CACHE_NAME
          )
          .map((key) => caches.delete(key))
      );

      await self.clients.claim();
    })()
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;

  if (request.method !== 'GET') return;

  const url = new URL(request.url);

  if (url.origin !== self.location.origin) return;

  if (request.mode === 'navigate') {
    event.respondWith(
      fetch(request).catch(async () => {
        return await caches.match('index.html');
      })
    );
    return;
  }

  event.respondWith(
    caches.match(request).then((cached) => {
      return cached || fetch(request);
    })
  );
});
