/*
 * Where the app runs, and what the shell does there.
 *
 * Electron's preload script (`electron/preload.cjs`) sets `window.joineryHost`. A browser tab
 * has no such object.
 */
export function hostPlatform(host = globalThis.joineryHost) {
  return host?.platform ?? 'browser'
}

export function shellFor(platform = hostPlatform()) {
  return {
    // macOS vibrancy and Windows Mica are behind the window. The page must be clear to show
    // them, and that is what `native` does. A browser tab has only CSS glass.
    material: platform === 'darwin' || platform === 'win32' ? 'native' : 'glass',
    // Only macOS draws its window controls at the start of the title bar.
    controls: platform === 'darwin' ? 'start' : 'none',
  }
}
