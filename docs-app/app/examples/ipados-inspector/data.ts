/** How near the camera is. */
export type Shot = 'Wide' | 'Medium' | 'Close'

export const SHOTS: Shot[] = ['Wide', 'Medium', 'Close']

/** One frame of the storyboard. */
export interface Frame {
  /** Its place in the film, from 1. */
  number: number
  title: string
  shot: Shot
  seconds: number
  notes: string
}

/** The fields of a frame that the inspector changes. */
export type FrameField = 'title' | 'shot' | 'notes'

export const DOCUMENT = 'Harbour lights'

const frames = (...rows: [title: string, shot: Shot, seconds: number, notes?: string][]): Frame[] =>
  rows.map(([title, shot, seconds, notes = ''], index) => ({
    number: index + 1,
    title,
    shot,
    seconds,
    notes,
  }))

export const FRAMES: Frame[] = frames(
  ['Fog over the harbour', 'Wide', 8, 'Start before sunrise. The camera does not move.'],
  ['The lighthouse', 'Wide', 5, 'The lamp turns two times.'],
  ['Mira opens the shutters', 'Medium', 4],
  ['Kettle on the stove', 'Close', 3],
  ['The radio starts', 'Close', 4, 'The weather report is the only sound.'],
  ['Boots by the door', 'Close', 2],
  ['Mira walks to the pier', 'Wide', 9],
  ['Ropes and nets', 'Medium', 4],
  ['The boat engine', 'Close', 3],
  ['Leaving the harbour', 'Wide', 10, 'Follow the boat from the pier.'],
  ['Gulls behind the boat', 'Medium', 5],
  ['Hands on the wheel', 'Close', 3],
  ['The first net', 'Medium', 6],
  ['Dark clouds', 'Wide', 5],
  ['Mira reads the sky', 'Close', 4],
  ['The wind rises', 'Medium', 5],
  ['Waves over the bow', 'Wide', 7, 'Use the long lens from the second boat.'],
  ['The lamp in the storm', 'Wide', 6],
  ['Turning back', 'Medium', 5],
  ['The harbour wall', 'Wide', 6],
  ['A rope thrown', 'Close', 3],
  ['Safe at the pier', 'Medium', 5],
  ['Tea in the kitchen', 'Close', 4],
  ['The lamp at night', 'Wide', 8, 'The last frame. Hold it for the titles.'],
)
