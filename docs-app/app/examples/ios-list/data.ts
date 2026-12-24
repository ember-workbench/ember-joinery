/** A notification: a row of the list. */
export interface Notice {
  id: number
  title: string
  text: string
  time: string
  unread: boolean
}

/** A part of the list with a header that sticks. */
export interface NoticeSection {
  title: string
  notices: Notice[]
}

const notice = (id: number, title: string, text: string, time: string, unread = false): Notice => ({
  id,
  title,
  text,
  time,
  unread,
})

export const SECTIONS: NoticeSection[] = [
  {
    title: 'Today',
    notices: [
      notice(1, 'Build 482 passed', 'main · 6 min 12 s · 1,204 tests', '10:14', true),
      notice(2, 'Priya asked for a review', 'Add retry to the upload queue', '09:51', true),
      notice(3, 'Disk use is at 82%', 'db-eu-2 · the limit is 90%', '09:20', true),
      notice(4, 'Certificate renewed', 'api.fernway.example · valid for 90 days', '07:02'),
      notice(5, 'Nightly backup finished', '41 GB in 18 min', '03:30'),
    ],
  },
  {
    title: 'Yesterday',
    notices: [
      notice(6, 'Build 481 failed', 'main · 2 tests failed in checkout', '18:44'),
      notice(7, 'Marek merged a change', 'Remove the old price table', '17:10'),
      notice(8, 'Response time is high', 'eu-west · 840 ms for 5 minutes', '15:36'),
      notice(9, 'New member: Lotte Brandt', 'She joined the team Platform', '11:05'),
      notice(10, 'Invoice paid', 'March · 1,280.00', '09:00'),
    ],
  },
  {
    title: 'Earlier',
    notices: [
      notice(11, 'Version 4.2 is live', 'Released to all regions', 'Mon'),
      notice(12, 'Priya left a comment', 'Can we keep the old key for a week?', 'Mon'),
      notice(13, 'Maintenance is complete', 'db-eu-1 was offline for 4 minutes', 'Sun'),
      notice(14, 'API key expires soon', 'The key "deploy" expires in 7 days', 'Sat'),
      notice(15, 'Weekly report', '99.98% uptime · 3 incidents', 'Fri'),
      notice(16, 'Build 474 passed', 'release/4.2 · 5 min 48 s', 'Fri'),
    ],
  },
]

/** What a refresh brings, one for each refresh, and then the first one again. */
export const INCOMING = [
  { title: 'Deploy to staging finished', text: 'Build 482 · 3 services' },
  { title: 'Marek asked for a review', text: 'Move the reports to the new queue' },
  { title: 'Disk use is back to 61%', text: 'db-eu-2 · old logs removed' },
]
