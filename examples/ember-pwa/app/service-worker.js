import { tracked } from '@glimmer/tracking'

class Updates {
  /** A new version of the service worker that waits to start, or `null`. */
  @tracked waiting = null

  /** Starts the new version. The page loads again when it has control. */
  apply = () => this.waiting?.postMessage({ type: 'SKIP_WAITING' })
}

/** The Settings tab shows an Update button while `updates.waiting` is set. */
export const updates = new Updates()

export async function registerServiceWorker() {
  if (!('serviceWorker' in navigator)) return
  const registration = await navigator.serviceWorker.register('/sw.js')
  const track = worker => {
    // The first worker has no worker before it: it starts without a question.
    const ready = () => {
      if (worker.state === 'installed' && navigator.serviceWorker.controller) {
        updates.waiting = worker
      }
    }
    worker.addEventListener('statechange', ready)
    ready()
  }
  if (registration.waiting) track(registration.waiting)
  registration.addEventListener('updatefound', () => track(registration.installing))
  // The page loaded its scripts and styles before the first worker had control. The worker
  // puts them in its cache, so the next start works with no network.
  const { active } = await navigator.serviceWorker.ready
  const urls = performance.getEntriesByType('resource').map(entry => entry.name)
  active.postMessage({ type: 'CACHE_LOADED', urls })
  // The first worker takes control of this page when it starts. That is not an update.
  const hadController = Boolean(navigator.serviceWorker.controller)
  navigator.serviceWorker.addEventListener('controllerchange', () => {
    if (hadController) location.reload()
  })
}
