import { Compass, Headphones, LibraryBig, Radio } from 'lucide'
import type { IconNode } from 'lucide'

/** A mix, a genre, a station or an album: a row of a tab, and the screen that it pushes. */
export interface Entry {
  title: string
  note: string
  /** What its screen lists. */
  lines: string[]
}

/** A top-level section of the app: an item of the tab bar, with a stack of its own. */
export interface Tab {
  id: string
  title: string
  icon: IconNode
  entries: Entry[]
}

const TRACKS = [
  'Low Tide · Marlowe Quartet',
  'Paper Lanterns · Odile Renn',
  'Slow Train North · The Halvorsens',
  'Glasshouse · Imre Solano',
  'Second Summer · Wren & Co.',
  'Night Ferry · Tomas Aldane',
  'Field Notes · Juniper Vale',
  'Copper Sky · Asha Lind',
  'Small Hours · Marlowe Quartet',
  'Open Water · Odile Renn',
  'Harbour Lights · The Halvorsens',
  'Tin Roof · Imre Solano',
]

/** Eight tracks for a screen, from a different place in the list for each entry. */
const tracks = (from: number): string[] =>
  Array.from({ length: 8 }, (_, index) => TRACKS[(from + index) % TRACKS.length]!)

const entry = (title: string, note: string, from: number): Entry => ({
  title,
  note,
  lines: tracks(from),
})

export const TABS: Tab[] = [
  {
    id: 'listen',
    title: 'Listen',
    icon: Headphones,
    entries: [
      entry('Morning Mix', 'Made for you · 32 tracks', 0),
      entry('Low Tide', 'Album · Marlowe Quartet', 8),
      entry('Focus Flow', 'No words · 2 h 14 min', 3),
      entry('New This Week', 'Updated on Friday · 40 tracks', 5),
      entry('Evening Wind Down', 'Made for you · 25 tracks', 7),
      entry('Repeat', 'What you play most · 50 tracks', 1),
      entry('Kitchen Radio', 'Bright and easy · 3 h', 9),
      entry('Rainy Day Jazz', 'Piano and brushes · 28 tracks', 2),
      entry('Long Run', '165 beats per minute · 1 h 30 min', 4),
      entry('Sunday Papers', 'Slow and warm · 36 tracks', 6),
      entry('Friends Mix', 'From 6 friends · 48 tracks', 10),
      entry('Deep Cuts', 'Songs that you missed · 30 tracks', 11),
    ],
  },
  {
    id: 'browse',
    title: 'Browse',
    icon: Compass,
    entries: [
      entry('Jazz', '1,204 albums', 2),
      entry('Folk', '860 albums', 6),
      entry('Electronic', '2,310 albums', 4),
      entry('Classical', '3,480 albums', 8),
      entry('Soul', '742 albums', 1),
      entry('Ambient', '515 albums', 3),
      entry('Indie', '1,930 albums', 5),
      entry('Blues', '688 albums', 7),
      entry('Latin', '1,120 albums', 9),
      entry('Soundtracks', '450 albums', 10),
      entry('Country', '905 albums', 11),
      entry('Choral', '260 albums', 0),
    ],
  },
  {
    id: 'radio',
    title: 'Radio',
    icon: Radio,
    entries: [
      entry('Tidewater FM', 'Live · Coastal jazz', 0),
      entry('Station North', 'Live · New folk', 6),
      entry('The Night Shift', 'Live · Ambient until 06:00', 3),
      entry('Radio Glasshouse', 'Live · Electronic', 4),
      entry('Marlowe Quartet Radio', 'From an artist that you follow', 8),
      entry('Odile Renn Radio', 'From an artist that you follow', 1),
      entry('Breakfast Club', 'Weekdays · 07:00 to 10:00', 9),
      entry('Vinyl Hour', 'Saturdays · 18:00', 2),
      entry('World Service', 'Live · Music from 40 countries', 5),
      entry('Concert Hall', 'Live · Tonight at 19:30', 7),
      entry('The Archive', 'Sessions from 1962 to 1989', 10),
      entry('Local Bands', 'Live · From your city', 11),
    ],
  },
  {
    id: 'library',
    title: 'Library',
    icon: LibraryBig,
    entries: [
      entry('Liked Songs', '418 tracks', 5),
      entry('Downloaded', '96 tracks · 1.2 GB', 7),
      entry('Road Trip 2024', 'Playlist · 64 tracks', 9),
      entry('Dinner Party', 'Playlist · 31 tracks', 11),
      entry('Glasshouse', 'Album · Imre Solano', 3),
      entry('Second Summer', 'Album · Wren & Co.', 4),
      entry('Night Ferry', 'Album · Tomas Aldane', 5),
      entry('Field Notes', 'Album · Juniper Vale', 6),
      entry('Copper Sky', 'Album · Asha Lind', 7),
      entry('Slow Train North', 'Album · The Halvorsens', 2),
      entry('Paper Lanterns', 'Album · Odile Renn', 1),
      entry('Workshop', 'Playlist · 22 tracks', 0),
    ],
  },
]

/** The track in the mini player. */
export const NOW_PLAYING = { title: 'Low Tide', artist: 'Marlowe Quartet' }

/** Each entry with `query` in its title, for the search screen. Each title shows one time. */
export function search(query: string): Entry[] {
  const text = query.trim().toLowerCase()
  if (!text) return []
  const found = new Map<string, Entry>()
  for (const tab of TABS) {
    for (const item of tab.entries) {
      if (item.title.toLowerCase().includes(text) && !found.has(item.title)) {
        found.set(item.title, item)
      }
    }
  }
  return [...found.values()]
}
