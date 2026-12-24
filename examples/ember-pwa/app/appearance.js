// The user's appearance settings. They are on <html>, where Joinery's materials read them.
const KEY = 'ember-pwa:appearance'
const DEFAULTS = { glass: true, reduceTransparency: false }

export function loadAppearance() {
  try {
    return { ...DEFAULTS, ...JSON.parse(localStorage.getItem(KEY)) }
  } catch {
    // The browser blocks the storage, or the value is not JSON.
    return { ...DEFAULTS }
  }
}

export function applyAppearance(appearance) {
  const root = document.documentElement
  if (appearance.glass) root.dataset.jnMaterial = 'glass'
  else delete root.dataset.jnMaterial
  // Safari has no `prefers-reduced-transparency` query, so this setting stands in for it.
  if (appearance.reduceTransparency) root.dataset.jnTransparency = 'reduced'
  else delete root.dataset.jnTransparency
  try {
    localStorage.setItem(KEY, JSON.stringify(appearance))
  } catch {
    // The browser blocks the storage. The setting stays until the page closes.
  }
}

/** Joinery's dark theme is the `dark` class. The app follows the system's colour scheme. */
export function followColorScheme() {
  const dark = matchMedia('(prefers-color-scheme: dark)')
  const update = () => document.documentElement.classList.toggle('dark', dark.matches)
  dark.addEventListener('change', update)
  update()
}
