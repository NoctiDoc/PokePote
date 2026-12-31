/* PokéPote Service Worker — v7-P3 Échanges Amis Atomiques (47 cartes) */
const CACHE_NAME = 'pokepote-v7-p3';
const ASSETS = [
  "./",
  "./index.html",
  "./config.js",
  "./manifest.json",
  "./cards/01-gratteo.webp",
  "./cards/02-quaranteo.webp",
  "./cards/03-patient-zero.webp",
  "./cards/04-benchuin.webp",
  "./cards/05-benouxor.webp",
  "./cards/06-chui-titan.webp",
  "./cards/07-volanis.webp",
  "./cards/08-ricarnaque.webp",
  "./cards/09-pastisscroc.webp",
  "./cards/10-prestidigeo.webp",
  "./cards/11-magi-bourre.webp",
  "./cards/12-ko-cadabra.webp",
  "./cards/13-morgouche.webp",
  "./cards/14-insou-morgan.webp",
  "./cards/15-melanchoc.webp",
  "./cards/16-julespliff.webp",
  "./cards/17-pastisjules.webp",
  "./cards/18-uptemjules.webp",
  "./cards/19-majidrague.webp",
  "./cards/20-charmajid.webp",
  "./cards/21-charomajid.webp",
  "./cards/22-flageobeuf.webp",
  "./cards/23-daubuff.webp",
  "./cards/24-uptembeuf.webp",
  "./cards/25-jeregourdin.webp",
  "./cards/26-jereconda.webp",
  "./cards/27-jerecolosse.webp",
  "./cards/28-chloedrame.webp",
  "./cards/29-dramachloe.webp",
  "./cards/30-apocachloe.webp",
  "./cards/31-alexcasque.webp",
  "./cards/32-casquexandre.webp",
  "./cards/33-alexcasko.webp",
  "./cards/34-axelmode.webp",
  "./cards/35-axeltempo.webp",
  "./cards/36-uptempaxelle.webp",
  "./cards/37-mamapetrin.webp",
  "./cards/38-mamagalere.webp",
  "./cards/39-mamalegende.webp",
  "./cards/s07-odonnells.webp",
  "./cards/s08-le32.webp",
  "./cards/t01-doliprane.webp",
  "./cards/t02-kebab.webp",
  "./cards/t03-uber.webp",
  "./cards/t04-tournee.webp",
  "./cards/t05-videur.webp",
  "./cards/t06-after.webp",
  "./icons/apple-touch-icon.png",
  "./icons/emblem.webp",
  "./icons/favicon-32.png",
  "./icons/icon-192.png",
  "./icons/icon-512.png"
];

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME).then(cache => cache.addAll(ASSETS)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(keys => Promise.all(keys.filter(k => k !== CACHE_NAME).map(k => caches.delete(k)))).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', event => {
  if (event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin) return;

  const isDynamic = event.request.mode === 'navigate'
    || url.pathname.endsWith('/')
    || url.pathname.endsWith('/index.html')
    || url.pathname.endsWith('/config.js');

  if (isDynamic) {
    event.respondWith(
      fetch(event.request).then(resp => {
        if (resp && resp.ok) {
          const copy = resp.clone();
          caches.open(CACHE_NAME).then(cache => cache.put(event.request, copy));
        }
        return resp;
      }).catch(() => caches.match(event.request))
    );
    return;
  }

  event.respondWith(
    caches.match(event.request).then(cached => {
      const network = fetch(event.request).then(resp => {
        if (resp && resp.ok && resp.type === 'basic') {
          const copy = resp.clone();
          caches.open(CACHE_NAME).then(cache => cache.put(event.request, copy));
        }
        return resp;
      }).catch(() => cached);
      return cached || network;
    })
  );
});
