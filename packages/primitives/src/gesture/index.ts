/**
 * Pointer gestures and camera state for views that pan, zoom and orbit: Joinery's
 * `PanZoom` and `CameraControls` use it, and so can an app's own view.
 *
 * - `GestureMachine` (a Switchyard machine) turns a drag, a wheel and a two-pointer pinch into
 *   calls on its host; `gestureMachine(owner, host)` starts one for a component.
 * - The `gesture` modifier feeds it an element's events.
 * - `Camera2D` and `Camera3D` are the states, and the functions beside them (`zoom2D`,
 *   `orbit3D`, `pan3D`…) compute the next state, within limits.
 */
export * from './camera.ts'
export * from './machine.ts'
export * from './modifier.ts'
