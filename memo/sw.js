// Lets the notepad open without a connection. The page itself comes from the network when it answers within 3 seconds, else from the saved copy.
// Pictures come from the saved copy and are refreshed in the background.
var CACHE = 'watashi-memo-v2';
var FILES = ['./', 'art.jpg', 'icon-180.png', 'manifest.webmanifest'];
self.addEventListener('install', function (e) {
  e.waitUntil(caches.open(CACHE).then(function (c) { return c.addAll(FILES.map(function (f) { return new Request(f, { cache: 'reload' }); })); }).then(function () { return self.skipWaiting(); }));
});
self.addEventListener('activate', function (e) {
  e.waitUntil(caches.keys().then(function (keys) {
    return Promise.all(keys.filter(function (k) { return k.indexOf('watashi-memo-') === 0 && k !== CACHE; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});
self.addEventListener('fetch', function (e) {
  if (e.request.method !== 'GET' || e.request.url.indexOf(self.registration.scope) !== 0) return;
  var key = e.request.mode === 'navigate' ? './' : e.request;
  e.respondWith(caches.open(CACHE).then(function (c) {
    return c.match(key).then(function (hit) {
      var net = fetch(e.request).then(function (r) { if (r.ok) return c.put(key, r.clone()).then(function () { return r; }); return r; });
      if (!hit) return net;
      e.waitUntil(net.catch(function () {}));
      if (key === './') return Promise.race([
        net.then(function (r) { return r.ok ? r : hit; }, function () { return hit; }),
        new Promise(function (ok) { setTimeout(function () { ok(hit); }, 3000); })
      ]);
      return hit;
    });
  }));
});
