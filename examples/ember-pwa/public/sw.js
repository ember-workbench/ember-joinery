/*
 * The service worker: the app starts with no network.
 *
 * - On install, it puts the page and the files of `public/` in the cache. When it has control,
 *   the page sends the list of the files that it loaded, and they go in the cache too.
 * - A navigation goes to the network first. With no network, the cached page answers, and the
 *   router shows the route.
 * - A static file comes from the cache first. The build puts a hash in the name of each
 *   script and style sheet, so a cached file is never old.
 *
 * Change VERSION when a file in `public/` changes: those names have no hash.
 */
const VERSION = 'v1'
const CACHE_PREFIX = 'ember-pwa-'
const CACHE = `${CACHE_PREFIX}${VERSION}`
const PAGE = '/'
const PUBLIC_FILES = ['/manifest.webmanifest', '/icon.svg', '/icon-maskable.svg']

async function precache() {
  const cache = await caches.open(CACHE)
  await cache.addAll([PAGE, ...PUBLIC_FILES])
}

// shortcut: the cache has the files that the first screen loaded. A lazy chunk goes in the
// cache on its first use. Use a build manifest if each chunk must load with no network.
async function cacheLoaded(urls) {
  const sameOrigin = urls.filter(url => new URL(url).origin === self.location.origin)
  const cache = await caches.open(CACHE)
  await Promise.allSettled(sameOrigin.map(async url => (await cache.match(url)) ?? cache.add(url)))
}

async function dropOldCaches() {
  const names = await caches.keys()
  // Only this app's caches: another app on the same origin keeps its own.
  const old = names.filter(name => name.startsWith(CACHE_PREFIX) && name !== CACHE)
  await Promise.all(old.map(name => caches.delete(name)))
}

async function networkFirst(request) {
  try {
    const response = await fetch(request)
    // Only the app's page is the offline page: a navigation to a file (an icon, the manifest)
    // must not take its place.
    const isPage = response.headers.get('content-type')?.startsWith('text/html')
    if (response.ok && isPage) (await caches.open(CACHE)).put(PAGE, response.clone())
    return response
  } catch {
    // No network: each route of the app is the same page.
    return (await caches.match(PAGE)) ?? Response.error()
  }
}

async function cacheFirst(request) {
  // The page asks for a script with other headers than the worker did when it filled the
  // cache. The file is the same, so `Vary` must not hide it.
  const cached = await caches.match(request, { ignoreVary: true })
  if (cached) return cached
  const response = await fetch(request)
  if (response.ok) (await caches.open(CACHE)).put(request, response.clone())
  return response
}

self.addEventListener('install', event => event.waitUntil(precache()))

self.addEventListener('activate', event => {
  event.waitUntil(dropOldCaches().then(() => self.clients.claim()))
})

// A new worker waits until the page tells it to start, so open tabs do not change version
// while the user works. The page also sends the files that it loaded before the worker had
// control: the build puts a hash in their names, so the worker cannot know them.
self.addEventListener('message', event => {
  if (event.data?.type === 'SKIP_WAITING') self.skipWaiting()
  if (event.data?.type === 'CACHE_LOADED') event.waitUntil(cacheLoaded(event.data.urls))
})

self.addEventListener('fetch', event => {
  const { request } = event
  if (request.method !== 'GET' || new URL(request.url).origin !== self.location.origin) return
  event.respondWith(request.mode === 'navigate' ? networkFirst(request) : cacheFirst(request))
})
