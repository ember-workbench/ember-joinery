import { waitForPromise } from '@ember/test-waiters'

/** Resolves once the video has a frame to draw, or at once if it has one. */
function firstFrame(video: HTMLVideoElement): Promise<void> {
  if (video.readyState >= HTMLMediaElement.HAVE_CURRENT_DATA && video.videoWidth) {
    return Promise.resolve()
  }
  return new Promise((resolve, reject) => {
    const done = () => {
      video.removeEventListener('loadeddata', done)
      video.removeEventListener('error', failed)
      resolve()
    }
    const failed = () => {
      video.removeEventListener('loadeddata', done)
      video.removeEventListener('error', failed)
      reject(new Error('The video has no frame.'))
    }
    video.addEventListener('loadeddata', done)
    video.addEventListener('error', failed)
  })
}

async function draw(video: HTMLVideoElement, type: string, quality: number): Promise<Blob> {
  await firstFrame(video)
  const width = video.videoWidth
  const height = video.videoHeight
  if (!width || !height) throw new Error('The video has no frame yet.')
  const canvas = document.createElement('canvas')
  canvas.width = width
  canvas.height = height
  canvas.getContext('2d')!.drawImage(video, 0, 0, width, height)
  return new Promise((resolve, reject) =>
    canvas.toBlob(
      blob => (blob ? resolve(blob) : reject(new Error('The photo could not be encoded.'))),
      type,
      quality,
    ),
  )
}

/**
 * The frame that a `<video>` shows now, as an image: drawn to a canvas at the video's own size,
 * then encoded. JPEG by default, at quality 0.92. It waits for the first frame if the video has
 * none yet, and `settled()` waits for it.
 *
 *   const photo = await photoOf(video)
 */
export function photoOf(
  video: HTMLVideoElement,
  { type = 'image/jpeg', quality = 0.92 }: { type?: string; quality?: number } = {},
): Promise<Blob> {
  return waitForPromise(draw(video, type, quality))
}
