/** A message of the inbox: a row of the list, and the screen that it pushes. */
export interface Message {
  id: number
  from: string
  initials: string
  subject: string
  time: string
  unread: boolean
  /** The paragraphs of the message. The first one is also the preview in the list. */
  body: string[]
}

export const MESSAGES: Message[] = [
  {
    id: 1,
    from: 'Ines Okafor',
    initials: 'IO',
    subject: 'Plans for the open day',
    time: '09:42',
    unread: true,
    body: [
      'We have 140 persons on the list for Saturday, which is more than the hall can hold at one time.',
      'I suggest two sessions, one at 10:00 and one at 14:00. Each visitor then gets a seat for the talk, and the kitchen has an hour between them.',
      'Can you tell me today if the second projector is free? I must send the programme to the printer tomorrow morning.',
      'Thank you for the photographs from last year. I used three of them on the poster.',
    ],
  },
  {
    id: 2,
    from: 'Fennel & Rye Bakery',
    initials: 'FR',
    subject: 'Your invoice for March',
    time: '08:15',
    unread: true,
    body: [
      'Your invoice for March is ready. The total is 184.50, and the date of payment is 14 April.',
      'The invoice lists 22 deliveries. The delivery of 9 March has a credit of 6.00 for the loaf that was missing.',
    ],
  },
  {
    id: 3,
    from: 'Tomas Aldane',
    initials: 'TA',
    subject: 'Re: Bass amp for Friday',
    time: 'Yesterday',
    unread: false,
    body: [
      'Yes, you can use mine. It is in the van, behind the drum cases.',
      'The left input is noisy, so use the right one. Bring it back on Monday, please.',
    ],
  },
  {
    id: 4,
    from: 'Harbour Street Dental',
    initials: 'HD',
    subject: 'A reminder of your appointment',
    time: 'Yesterday',
    unread: true,
    body: [
      'You have an appointment with Dr. Lindqvist on Thursday 11 April at 15:30.',
      'If you cannot come, tell us a minimum of 24 hours before the appointment.',
    ],
  },
  {
    id: 5,
    from: 'Asha Lind',
    initials: 'AL',
    subject: 'Photos from the ridge',
    time: 'Yesterday',
    unread: false,
    body: [
      'Here are the photographs from Sunday. The light on the last climb was very good.',
      'I put all 48 in the shared album. Tell me which ones you want as prints.',
    ],
  },
  {
    id: 6,
    from: 'City Library',
    initials: 'CL',
    subject: 'Two books are ready for you',
    time: 'Monday',
    unread: false,
    body: [
      'The two books that you reserved are at the desk of the central branch.',
      'We keep them for seven days. After that, they go to the next reader on the list.',
    ],
  },
  {
    id: 7,
    from: 'Juniper Vale',
    initials: 'JV',
    subject: 'Draft of chapter four',
    time: 'Monday',
    unread: true,
    body: [
      'The draft is attached. It is longer than the plan, because the scene at the station needed more room.',
      'Read the last three pages first. I am not sure that the end of the chapter is clear.',
    ],
  },
  {
    id: 8,
    from: 'Northline Rail',
    initials: 'NR',
    subject: 'Your tickets to Aldermoor',
    time: 'Sunday',
    unread: false,
    body: [
      'Your tickets for 19 April are attached. The train leaves from platform 4 at 07:52.',
      'Seats 31 and 32 are in coach C. Show the code on your phone at the gate.',
    ],
  },
  {
    id: 9,
    from: 'Imre Solano',
    initials: 'IS',
    subject: 'Dinner on the 20th',
    time: 'Sunday',
    unread: false,
    body: [
      'We booked a table for eight at 19:30. The restaurant is the one next to the old cinema.',
      'Tell me if you bring a guest, and I will change the booking.',
    ],
  },
  {
    id: 10,
    from: 'Wren & Co.',
    initials: 'WC',
    subject: 'Your order is on its way',
    time: 'Saturday',
    unread: false,
    body: [
      'Your order of two oak shelves left our workshop this morning.',
      'The carrier delivers on a weekday between 08:00 and 18:00. A signature is necessary.',
    ],
  },
  {
    id: 11,
    from: 'Odile Renn',
    initials: 'OR',
    subject: 'Notes from the committee',
    time: 'Friday',
    unread: false,
    body: [
      'The committee agreed on the budget for the garden. The new fence is in it, the shed is not.',
      'The next meeting is on 2 May. I will send the agenda one week before.',
    ],
  },
  {
    id: 12,
    from: 'Marlowe Housing',
    initials: 'MH',
    subject: 'Work on the roof next week',
    time: 'Thursday',
    unread: false,
    body: [
      'A contractor will repair the roof of the building from Monday to Wednesday.',
      'Keep the windows on the top floor closed during the work, and move bicycles from the yard.',
    ],
  },
]
