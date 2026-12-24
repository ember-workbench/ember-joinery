/**
 * The state of a 2D view: how far its content has moved, in CSS pixels of the view, and how
 * much it is scaled. The content's top left corner is at (`x`, `y`) and it is `zoom` times its
 * own size.
 */
export interface Camera2D {
  x: number
  y: number
  zoom: number
}

/**
 * The state of a 3D orbit camera: the point it looks at, and where it is around that point.
 * `azimuth` turns around the vertical axis, in degrees (0 looks from the front, along -Z;
 * 90 from the right side). `elevation` is the angle above the horizon, in degrees (90 looks
 * straight down). `distance` is how far the camera is from `target`, in scene units.
 */
export interface Camera3D {
  target: [number, number, number]
  azimuth: number
  elevation: number
  distance: number
}

/** How far a 2D view zooms. */
export interface ZoomLimits {
  minZoom: number
  maxZoom: number
}

/** How far a 3D camera moves. */
export interface OrbitLimits {
  minDistance: number
  maxDistance: number
  minElevation: number
  maxElevation: number
}

export const DEFAULT_CAMERA_2D: Readonly<Camera2D> = Object.freeze({ x: 0, y: 0, zoom: 1 })

export const DEFAULT_ZOOM_LIMITS: Readonly<ZoomLimits> = Object.freeze({
  minZoom: 0.25,
  maxZoom: 8,
})

export const DEFAULT_CAMERA_3D: Readonly<Camera3D> = Object.freeze({
  target: [0, 0, 0] as [number, number, number],
  azimuth: 30,
  elevation: 20,
  distance: 5,
})

export const DEFAULT_ORBIT_LIMITS: Readonly<OrbitLimits> = Object.freeze({
  minDistance: 0.5,
  maxDistance: 100,
  minElevation: -90,
  maxElevation: 90,
})

/** `value`, kept between `min` and `max`. */
export function clamp(value: number, min: number, max: number): number {
  return Math.min(Math.max(value, min), max)
}

/** A number with no more than 4 decimals, so repeated steps do not add float noise. */
function tidy(value: number): number {
  return Math.round(value * 10000) / 10000
}

/** The zoom kept within the limits. */
export function clampZoom(zoom: number, limits: ZoomLimits = DEFAULT_ZOOM_LIMITS): number {
  return clamp(zoom, limits.minZoom, limits.maxZoom)
}

/** A 2D state with its zoom within the limits. */
export function clamp2D(state: Camera2D, limits: ZoomLimits = DEFAULT_ZOOM_LIMITS): Camera2D {
  return { x: state.x, y: state.y, zoom: clampZoom(state.zoom, limits) }
}

/** The 2D state moved by (`dx`, `dy`) CSS pixels. */
export function pan2D(state: Camera2D, dx: number, dy: number): Camera2D {
  return { x: tidy(state.x + dx), y: tidy(state.y + dy), zoom: state.zoom }
}

/**
 * The 2D state zoomed by `factor` around a point of the view (`originX`, `originY`, in CSS
 * pixels from its top left corner): that point of the content stays where it is.
 */
export function zoom2D(
  state: Camera2D,
  factor: number,
  originX: number,
  originY: number,
  limits: ZoomLimits = DEFAULT_ZOOM_LIMITS,
): Camera2D {
  const zoom = clampZoom(state.zoom * factor, limits)
  const scale = zoom / state.zoom
  return {
    x: tidy(originX - (originX - state.x) * scale),
    y: tidy(originY - (originY - state.y) * scale),
    zoom: tidy(zoom),
  }
}

/**
 * The 2D state that shows all of a content of `contentWidth` × `contentHeight` in a view of
 * `viewWidth` × `viewHeight`, centred, at the largest zoom the limits allow.
 */
export function fit2D(
  contentWidth: number,
  contentHeight: number,
  viewWidth: number,
  viewHeight: number,
  limits: ZoomLimits = DEFAULT_ZOOM_LIMITS,
): Camera2D {
  if (!(contentWidth > 0 && contentHeight > 0 && viewWidth > 0 && viewHeight > 0)) {
    return { ...DEFAULT_CAMERA_2D }
  }
  const zoom = clampZoom(Math.min(viewWidth / contentWidth, viewHeight / contentHeight), limits)
  return {
    x: tidy((viewWidth - contentWidth * zoom) / 2),
    y: tidy((viewHeight - contentHeight * zoom) / 2),
    zoom: tidy(zoom),
  }
}

/** An angle in degrees, in the range (-180, 180]. */
export function normalizeAngle(degrees: number): number {
  let angle = degrees % 360
  if (angle <= -180) angle += 360
  if (angle > 180) angle -= 360
  return tidy(angle)
}

/** A 3D state with its distance and elevation within the limits, and its azimuth normalized. */
export function clamp3D(state: Camera3D, limits: OrbitLimits = DEFAULT_ORBIT_LIMITS): Camera3D {
  return {
    target: [...state.target],
    azimuth: normalizeAngle(state.azimuth),
    elevation: tidy(clamp(state.elevation, limits.minElevation, limits.maxElevation)),
    distance: tidy(clamp(state.distance, limits.minDistance, limits.maxDistance)),
  }
}

/** The 3D camera turned by `dAzimuth` and raised by `dElevation` degrees. */
export function orbit3D(
  state: Camera3D,
  dAzimuth: number,
  dElevation: number,
  limits: OrbitLimits = DEFAULT_ORBIT_LIMITS,
): Camera3D {
  return clamp3D(
    { ...state, azimuth: state.azimuth + dAzimuth, elevation: state.elevation + dElevation },
    limits,
  )
}

/** The 3D camera moved `factor` times as far from its target (below 1 moves it closer). */
export function dolly3D(
  state: Camera3D,
  factor: number,
  limits: OrbitLimits = DEFAULT_ORBIT_LIMITS,
): Camera3D {
  return clamp3D({ ...state, distance: state.distance * factor }, limits)
}

const RADIANS = Math.PI / 180

/**
 * The camera's right and up directions, as unit vectors in the scene: a pan moves the target
 * along them, so the scene moves with the pointer.
 */
export function cameraAxes(state: Camera3D): {
  right: [number, number, number]
  up: [number, number, number]
} {
  const az = state.azimuth * RADIANS
  const el = state.elevation * RADIANS
  return {
    right: [Math.cos(az), 0, -Math.sin(az)],
    up: [-Math.sin(el) * Math.sin(az), Math.cos(el), -Math.sin(el) * Math.cos(az)],
  }
}

/**
 * The 3D camera with its target moved `right` and `up` scene units along the camera's own
 * axes: positive `right` moves the view to the right, positive `up` moves it up.
 */
export function pan3D(state: Camera3D, right: number, up: number): Camera3D {
  const axes = cameraAxes(state)
  const [tx, ty, tz] = state.target
  return {
    ...state,
    target: [
      tidy(tx + axes.right[0] * right + axes.up[0] * up),
      tidy(ty + axes.right[1] * right + axes.up[1] * up),
      tidy(tz + axes.right[2] * right + axes.up[2] * up),
    ],
  }
}

/**
 * Where the camera is in the scene. Elevation is kept just short of ±90 degrees, so a renderer
 * that looks at the target with a vertical up direction always has a defined view.
 */
export function cameraPosition(state: Camera3D): [number, number, number] {
  const az = state.azimuth * RADIANS
  const el = clamp(state.elevation, -89.99, 89.99) * RADIANS
  const [tx, ty, tz] = state.target
  return [
    tx + state.distance * Math.cos(el) * Math.sin(az),
    ty + state.distance * Math.sin(el),
    tz + state.distance * Math.cos(el) * Math.cos(az),
  ]
}
