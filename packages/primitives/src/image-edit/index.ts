/**
 * The edits of an image, as plain data that a test or an app's own editor can use: Joinery's
 * `ImageEditor` keeps its state in it.
 *
 * - `ImageEdit` holds the crop, the rotation and flip, the marks and the filters. The functions
 *   beside it (`rotateImage`, `setCrop`, `resizeCrop`, `addMark`…) each return a new edit.
 * - `EditHistory` is an undo history of plain values.
 * - `drawImageEdit()` draws an edit on a canvas, and `renderImageEdit()` encodes it as a `Blob`.
 */
export * from './edit.ts'
export * from './history.ts'
export * from './render.ts'
export * from './modifiers.ts'
