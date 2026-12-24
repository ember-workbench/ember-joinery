/**
 * Whether this browser can draw with WebGL: it asks a canvas of its own (not on the page) for a
 * `webgl2` or `webgl` context. A browser can say no for its own reasons: no GPU, WebGL turned
 * off, or too many contexts.
 */
export function hasWebGL(): boolean {
  if (!('document' in globalThis)) return false
  try {
    const canvas = document.createElement('canvas')
    const context = canvas.getContext('webgl2') ?? canvas.getContext('webgl')
    if (!context) return false
    // Give the context back now, rather than when the canvas is collected.
    context.getExtension('WEBGL_lose_context')?.loseContext()
    return true
  } catch {
    return false
  }
}
