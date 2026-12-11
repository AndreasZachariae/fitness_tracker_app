// Service worker of the web app (2.2.0).
//
// 1. Offline: on install it stores every file of this version (the list is
//    written in by scripts/build-web.sh) and then answers from that store,
//    so the app starts in the gym without network.
// 2. Isolation: it adds the headers for cross-origin isolation to every
//    answer (GitHub Pages cannot send them); with them Safari offers what
//    SQLite needs to keep the database in OPFS.
// 3. Updates: a new version waits until the app asks it to take over
//    (message „bodyfit-activate“ after a tap on „Neu laden“).
//
// The release app at /fitness_tracker_app/ leaves the DEV app below dev/
// alone (own worker, own store). Requests to other sites (the feedback
// form) are not touched.
'use strict';

// Filled in by scripts/build-web.sh.
const VERSION = "2.2.1-dev.129+100129-5c6570fa5ba3";
const FILES = [
  "assets/AssetManifest.bin",
  "assets/AssetManifest.bin.json",
  "assets/FontManifest.json",
  "assets/NOTICES",
  "assets/assets/fonts/Barlow-Bold.ttf",
  "assets/assets/fonts/Barlow-Medium.ttf",
  "assets/assets/fonts/Barlow-Regular.ttf",
  "assets/assets/fonts/Barlow-SemiBold.ttf",
  "assets/assets/fonts/BarlowSemiCondensed-Bold.ttf",
  "assets/assets/fonts/BarlowSemiCondensed-Medium.ttf",
  "assets/assets/fonts/BarlowSemiCondensed-SemiBold.ttf",
  "assets/assets/fonts/OFL.txt",
  "assets/assets/fonts/Roboto-LICENSE.txt",
  "assets/assets/fonts/Roboto-Regular.ttf",
  "assets/fonts/MaterialIcons-Regular.otf",
  "assets/packages/flutter_local_notifications_web/web/notifications_service_worker.js",
  "assets/packages/material_ui/shaders/ink_sparkle.frag",
  "assets/packages/wakelock_plus/assets/no_sleep.js",
  "assets/shaders/ink_sparkle.frag",
  "assets/shaders/stretch_effect.frag",
  "drift_worker.js",
  "flutter_bootstrap.js",
  "icons/Icon-180.png",
  "icons/Icon-192.png",
  "icons/Icon-512.png",
  "icons/Icon-maskable-192.png",
  "icons/Icon-maskable-512.png",
  "icons/favicon.png",
  "index.html",
  "main.dart.js",
  "manifest.json",
  "sqlite3.wasm",
  "version.json"
];
// Variants of CanvasKit: stored once the browser loads the one it uses.
const LAZY = [
  "canvaskit/canvaskit.js",
  "canvaskit/canvaskit.wasm",
  "canvaskit/chromium/canvaskit.js",
  "canvaskit/chromium/canvaskit.wasm",
  "canvaskit/webparagraph/canvaskit.js",
  "canvaskit/webparagraph/canvaskit.wasm"
];

const SCOPE = new URL(self.registration.scope);
const PREFIX = 'bodyfit:' + SCOPE.pathname + ':';
const CACHE = PREFIX + VERSION;
const INDEX = new URL('index.html', SCOPE).href;

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    // On an update also the CanvasKit variant the old version had stored:
    // the new version must start offline as well.
    const files = new Set(FILES);
    for (const name of await caches.keys()) {
      if (!name.startsWith(PREFIX) || name === CACHE) continue;
      for (const request of await (await caches.open(name)).keys()) {
        const path = new URL(request.url).pathname.slice(SCOPE.pathname.length);
        if (LAZY.includes(path)) files.add(path);
      }
    }
    // Past the HTTP cache: GitHub Pages lets browsers keep files for 10
    // minutes, which could mix two versions.
    await cache.addAll([...files].map((file) =>
      new Request(new URL(file, SCOPE).href, { cache: 'reload' })));
    // The very first worker starts at once; an update waits for the app.
    if (!self.registration.active) await self.skipWaiting();
  })());
});

self.addEventListener('message', (event) => {
  if (event.data === 'bodyfit-activate') self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(PREFIX) && name !== CACHE) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  if (!url.pathname.startsWith(SCOPE.pathname)) return;
  // The DEV app lives below the release app with its own worker.
  if (url.pathname.startsWith(SCOPE.pathname + 'dev/')) return;
  if (request.method !== 'GET') return;
  if (request.cache === 'only-if-cached' && request.mode !== 'same-origin') return;
  event.respondWith(answer(request));
});

async function answer(request) {
  const cache = await caches.open(CACHE);
  const stored = request.mode === 'navigate'
    ? await cache.match(INDEX)
    : await cache.match(request, { ignoreSearch: true });
  if (stored) return isolated(stored);
  const response = await fetch(request);
  const path = new URL(request.url).pathname.slice(SCOPE.pathname.length);
  if (response.ok && LAZY.includes(path)) {
    await cache.put(new URL(path, SCOPE).href, response.clone());
  }
  return isolated(response);
}

function isolated(response) {
  // Opaque and redirected answers cannot be rewritten.
  if (response.status === 0 || response.type === 'opaqueredirect') return response;
  const headers = new Headers(response.headers);
  headers.set('Cross-Origin-Embedder-Policy', 'require-corp');
  headers.set('Cross-Origin-Opener-Policy', 'same-origin');
  headers.set('Cross-Origin-Resource-Policy', 'same-origin');
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}
