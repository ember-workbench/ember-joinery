/** The title of the sample document. */
export const TITLE = 'Harbour guide'

export interface Section {
  heading: string
  paragraphs: string[]
}

/** The text of the sample document: long enough that the canvas scrolls. */
export const SECTIONS: Section[] = [
  {
    heading: 'Arrival',
    paragraphs: [
      'Each vessel calls the harbour office on channel 12 one hour before it reaches the outer buoy. The office gives the berth, the side to moor on, and the time of the pilot.',
      'A pilot is necessary for each vessel longer than 60 metres. The pilot comes on board at the outer buoy, and stays until the vessel is at its berth.',
    ],
  },
  {
    heading: 'Berths',
    paragraphs: [
      'The harbour has eight berths. Berths 1 to 4 are for containers, and each one has two cranes. Berths 5 and 6 are for bulk cargo. Berths 7 and 8 are for ferries and for vessels that wait.',
      'The depth at berths 1 to 6 is 11.5 metres at low water. The depth at berths 7 and 8 is 7 metres. The office tells each master the depth again on the day, because the dredger changes it.',
    ],
  },
  {
    heading: 'Cargo',
    paragraphs: [
      'The terminal works in three shifts, and it stops only for a storm warning. A crane moves about 28 containers in one hour. The gate for trucks is open from 05:00 to 23:00.',
      'Dangerous cargo goes to rows 60 to 64, which have their own drains and their own fire main. The agent sends the list of dangerous cargo one day before the vessel arrives.',
      'Reefer containers get power in rows 40 to 48. The terminal reads their temperature each hour, and it calls the agent when one is out of its limits.',
    ],
  },
  {
    heading: 'Safety',
    paragraphs: [
      'Each person on the quay wears a helmet, a bright jacket and safety shoes. Visitors get them at the east gate, and a guide stays with them.',
      'The speed limit on the quay is 20 kilometres per hour. Cranes and straddle carriers always go first. A driver who does not see the eyes of the crane operator stops and waits.',
    ],
  },
  {
    heading: 'Departure',
    paragraphs: [
      'The master asks for a departure time two hours before the vessel is ready. The office gives a time when the fairway is free, and it books the pilot and the tugs.',
      'The harbour dues are on the invoice that the agent gets on the next work day. The dues depend on the size of the vessel and on the hours at the berth.',
    ],
  },
]

/** The number of words in the document, for the status bar. */
export const WORDS = SECTIONS.flatMap(section => [section.heading, ...section.paragraphs])
  .join(' ')
  .split(/\s+/).length

export const FONTS = [
  { value: 'sans', label: 'Sans serif' },
  { value: 'serif', label: 'Serif' },
  { value: 'mono', label: 'Monospace' },
]

export const SPACINGS = [
  { value: '1', label: 'Single' },
  { value: '1.5', label: '1.5 lines' },
  { value: '2', label: 'Double' },
]
