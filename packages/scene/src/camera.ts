import { cameraPosition, type Camera3D } from '@ember-joinery/primitives/gesture'
import type { PerspectiveCamera } from 'three'

export type { Camera3D } from '@ember-joinery/primitives/gesture'

/**
 * Points a Three.js camera the way a `Camera3D` says: it moves to the state's position around
 * the target, with +Y up, and looks at the target. `CameraControls` gives the state.
 *
 *   applyCamera(camera, { target: [0, 0, 0], azimuth: 0, elevation: 0, distance: 5 })
 *   camera.position // (0, 0, 5): the front looks along -Z
 */
export function applyCamera(camera: PerspectiveCamera, state: Camera3D): PerspectiveCamera {
  const [x, y, z] = cameraPosition(state)
  camera.position.set(x, y, z)
  camera.up.set(0, 1, 0)
  camera.lookAt(state.target[0], state.target[1], state.target[2])
  camera.updateMatrixWorld()
  return camera
}

/** Gives a camera the aspect ratio of a view of `width` × `height`, and updates its projection. */
export function fitCamera(camera: PerspectiveCamera, width: number, height: number): void {
  if (!(width > 0 && height > 0)) return
  camera.aspect = width / height
  camera.updateProjectionMatrix()
}
