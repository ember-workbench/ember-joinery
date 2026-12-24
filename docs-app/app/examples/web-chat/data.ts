/** A channel or a direct message: one conversation in the sidebar. */
export interface Channel {
  id: string
  name: string
  kind: 'channel' | 'dm'
  topic: string
  members: string[]
  /** The number of messages that the user did not read. */
  unread?: number
}

export interface ChatMessage {
  id: string
  from: string
  time: string
  text: string
  /** Whether the user sent it. */
  mine?: boolean
}

export interface Mention {
  channel: string
  from: string
  time: string
  text: string
}

export const WORKSPACE = 'Lanternworks'

export const USER = { name: 'Zoe Abara', initials: 'ZA', title: 'Product designer' }

const TEAM = ['Zoe Abara', 'Mateo Rossi', 'Aiko Sato', 'Lena Fischer', 'Omar Haddad']

export const CHANNELS: Channel[] = [
  {
    id: 'general',
    name: 'general',
    kind: 'channel',
    topic: 'News for the whole company.',
    members: TEAM,
  },
  {
    id: 'design',
    name: 'design',
    kind: 'channel',
    topic: 'Reviews, files and questions about design.',
    members: ['Zoe Abara', 'Aiko Sato', 'Lena Fischer'],
    unread: 3,
  },
  {
    id: 'support',
    name: 'support',
    kind: 'channel',
    topic: 'Customer problems that need a second opinion.',
    members: ['Zoe Abara', 'Mateo Rossi', 'Omar Haddad'],
  },
  {
    id: 'launch',
    name: 'launch',
    kind: 'channel',
    topic: 'The plan for the release on June 20.',
    members: TEAM,
    unread: 1,
  },
  {
    id: 'mateo',
    name: 'Mateo Rossi',
    kind: 'dm',
    topic: 'Engineering lead. Local time 15:20.',
    members: ['Zoe Abara', 'Mateo Rossi'],
  },
  {
    id: 'aiko',
    name: 'Aiko Sato',
    kind: 'dm',
    topic: 'Brand designer. Local time 22:20.',
    members: ['Zoe Abara', 'Aiko Sato'],
  },
  {
    id: 'lena',
    name: 'Lena Fischer',
    kind: 'dm',
    topic: 'Researcher. On holiday until Monday.',
    members: ['Zoe Abara', 'Lena Fischer'],
  },
]

const chat = (
  channel: string,
  lines: [from: string, time: string, text: string][],
): ChatMessage[] =>
  lines.map(([from, time, text], index) => ({
    id: `${channel}-${index + 1}`,
    from,
    time,
    text,
    mine: from === USER.name,
  }))

export const MESSAGES: Record<string, ChatMessage[]> = {
  general: chat('general', [
    ['Omar Haddad', '09:02', 'Good morning. The office is closed on Friday for the move.'],
    ['Mateo Rossi', '09:05', 'Do we pack our own desks?'],
    ['Omar Haddad', '09:06', 'Yes. Boxes are in the kitchen from Wednesday.'],
    ['Zoe Abara', '09:10', 'I take two boxes. One is only for cables.'],
    ['Aiko Sato', '09:14', 'Can somebody water the plants before we go?'],
    ['Lena Fischer', '09:15', 'I do it on Thursday evening.'],
    ['Mateo Rossi', '09:31', 'The release notes for 4.2 are in the wiki. Please read them.'],
    ['Zoe Abara', '09:40', 'Read. The screenshot in section 3 is from the old design.'],
    ['Mateo Rossi', '09:42', 'Good catch. I replace it today.'],
    ['Omar Haddad', '10:05', 'Lunch order for Thursday: add your name to the sheet by noon.'],
    ['Aiko Sato', '10:07', 'Added. Vegetarian for me.'],
    ['Lena Fischer', '10:20', 'The interview recordings from last week are in the shared drive.'],
    ['Zoe Abara', '10:26', 'Thank you. I listen to them this afternoon.'],
    ['Omar Haddad', '10:48', 'Reminder: the all-hands meeting starts at 16:00.'],
  ]),
  design: chat('design', [
    ['Aiko Sato', '08:50', 'The new icon set is ready for review.'],
    ['Zoe Abara', '09:20', 'The stroke of the small sizes looks thin to me.'],
    ['Aiko Sato', '09:24', 'I can try 1.75 in place of 1.5.'],
    ['Lena Fischer', '09:58', 'Testers found the search icon faster in the new set.'],
    ['Aiko Sato', '10:12', 'Version 2 is in the file now.'],
  ]),
  support: chat('support', [
    ['Omar Haddad', '08:15', 'A customer cannot export a report with more than 5,000 rows.'],
    ['Mateo Rossi', '08:32', 'That is a known limit. The fix ships with 4.2.'],
    ['Zoe Abara', '08:40', 'Can we show the limit in the export dialog until then?'],
    ['Mateo Rossi', '08:44', 'Yes. One line of text is easy.'],
  ]),
  launch: chat('launch', [
    ['Mateo Rossi', 'Mon', 'Code freeze is on June 17.'],
    ['Zoe Abara', 'Mon', 'The landing page is ready on June 14.'],
    ['Omar Haddad', 'Tue', 'Who writes the email to customers?'],
  ]),
  mateo: chat('mateo', [
    ['Mateo Rossi', '11:02', 'Do you have ten minutes for the export dialog?'],
    ['Zoe Abara', '11:05', 'Yes. After lunch is good.'],
  ]),
  aiko: chat('aiko', [
    ['Aiko Sato', 'Yesterday', 'Thank you for the notes on the icons.'],
    ['Zoe Abara', 'Yesterday', 'They look good. Only the small sizes need work.'],
  ]),
  lena: chat('lena', [
    ['Lena Fischer', 'Fri', 'I am back on Monday. The recordings are in the drive.'],
  ]),
}

export const MENTIONS: Mention[] = [
  {
    channel: 'design',
    from: 'Aiko Sato',
    time: '10:12',
    text: '@Zoe version 2 is in the file now.',
  },
  {
    channel: 'launch',
    from: 'Omar Haddad',
    time: 'Tue',
    text: '@Zoe who writes the email to customers?',
  },
]

export const initials = (name: string) =>
  name
    .split(' ')
    .map(word => word[0])
    .join('')
