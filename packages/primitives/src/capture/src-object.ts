import { modifier } from 'ember-modifier'

/**
 * Shows a stream in a `<video>` (or `<audio>`): sets its `srcObject` and plays it. A new stream
 * replaces the old one, and removing the element lets go of it. It does not stop the stream.
 *
 *   <video muted playsinline {{srcObject this.stream}}></video>
 */
export const srcObject = modifier(
  (element: HTMLMediaElement, [stream]: [MediaStream | null | undefined]) => {
    element.srcObject = stream ?? null
    if (stream) element.play().catch(() => {})
    return () => {
      element.srcObject = null
    }
  },
)
