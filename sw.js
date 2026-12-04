const CACHE = 'kids-island-v42';
const ASSETS = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png'];
self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(ASSETS)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});

/* 页面导航走「网络优先」：有网永远拿最新版 index.html（刷新一次即可升级），断网回退缓存。
   其它静态资源（图标、manifest）走「缓存优先」，保证离线可用与加载速度。 */
function putCache(req, res) {
  const copy = res.clone();
  caches.open(CACHE).then(c => c.put(req, copy)).catch(() => {});
  return res;
}
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  const url = e.request.url;
  const isPage = e.request.mode === 'navigate' ||
    url.endsWith('/') || url.endsWith('/index.html') || url.includes('/index.html?');
  if (isPage) {
    e.respondWith(
      fetch(e.request).then(res => (res && res.ok) ? putCache(e.request, res) : caches.match(e.request).then(r => r || res))
        .catch(() => caches.match(e.request).then(r => r || caches.match('./index.html')))
    );
    return;
  }
  e.respondWith(
    caches.match(e.request).then(r => r || fetch(e.request).then(res => putCache(e.request, res))
      .catch(() => caches.match('./index.html')))
  );
});
