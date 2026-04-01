// Service worker config for background audio and offline support
const CACHE_NAME = 'nightmare-daily-v1';

// Files to cache for offline reading
const STATIC_CACHE = [
  '/',
  '/index.html',
  '/main.dart.js',
  '/manifest.json',
  '/icons/Icon-192.png',
  '/icons/Icon-512.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(STATIC_CACHE);
    })
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames
          .filter((name) => name !== CACHE_NAME)
          .map((name) => caches.delete(name))
      );
    })
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  // Network first for API calls, cache first for assets
  if (event.request.url.includes('firestore') ||
      event.request.url.includes('firebase') ||
      event.request.url.includes('whop')) {
    // Always network for data
    event.respondWith(fetch(event.request));
  } else {
    // Cache first for app shell
    event.respondWith(
      caches.match(event.request).then((cached) => {
        return cached || fetch(event.request).then((response) => {
          const clone = response.clone();
          caches.open(CACHE_NAME).then((cache) => {
            cache.put(event.request, clone);
          });
          return response;
        });
      })
    );
  }
});

// Keep audio playing when screen locks
self.addEventListener('message', (event) => {
  if (event.data === 'KEEP_ALIVE') {
    // Heartbeat to prevent service worker from sleeping during audio
    event.ports[0].postMessage('ALIVE');
  }
});