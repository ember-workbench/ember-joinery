import { Archive, File, Inbox, Plane, Receipt, Send, Tag, Trash2 } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** A folder or a label: one entry of the first column. */
export interface Mailbox {
  id: string
  title: string
  icon: IconNode
  kind: 'folder' | 'label'
}

export interface Message {
  id: string
  /** The id of its folder. */
  folder: string
  /** The id of its label. */
  label?: string
  from: string
  email: string
  subject: string
  time: string
  unread: boolean
  /** The paragraphs of the message. The first is the preview in the list. */
  body: string[]
}

export const PRODUCT = 'Postbox'

export const USER = { name: 'Iris Vandermeer', initials: 'IV' }

export const MAILBOXES: Mailbox[] = [
  { id: 'inbox', title: 'Inbox', icon: Inbox, kind: 'folder' },
  { id: 'drafts', title: 'Drafts', icon: File, kind: 'folder' },
  { id: 'sent', title: 'Sent', icon: Send, kind: 'folder' },
  { id: 'archive', title: 'Archive', icon: Archive, kind: 'folder' },
  { id: 'trash', title: 'Trash', icon: Trash2, kind: 'folder' },
  { id: 'work', title: 'Work', icon: Tag, kind: 'label' },
  { id: 'travel', title: 'Travel', icon: Plane, kind: 'label' },
  { id: 'receipts', title: 'Receipts', icon: Receipt, kind: 'label' },
]

const CLOSING = 'Tell me if you have questions. I am at my desk until five today.'

let count = 0

const message = (
  folder: string,
  from: string,
  subject: string,
  time: string,
  preview: string,
  options: { unread?: boolean; label?: string } = {},
): Message => ({
  id: `m${++count}`,
  folder,
  label: options.label,
  from,
  email: `${from.toLowerCase().replace(/[^a-z]+/g, '.')}@mail.example`,
  subject,
  time,
  unread: options.unread ?? false,
  body: [preview, CLOSING],
})

export const MESSAGES: Message[] = [
  message(
    'inbox',
    'Hana Okafor',
    'Contract draft for review',
    '09:42',
    'The draft of the supplier contract is attached. Clause 7 has the new payment terms.',
    { unread: true, label: 'work' },
  ),
  message(
    'inbox',
    'Skyline Air',
    'Your booking to Lisbon is confirmed',
    '09:10',
    'Your flight on June 18 leaves at 07:35 from gate B12. Check-in opens 24 hours before.',
    { unread: true, label: 'travel' },
  ),
  message(
    'inbox',
    'Lukas Meyer',
    'Minutes of the Monday meeting',
    '08:55',
    'Here are the minutes. We agreed on three actions, and two of them are yours.',
    { unread: true, label: 'work' },
  ),
  message(
    'inbox',
    'Corner Books',
    'Receipt for your order 48213',
    '08:31',
    'Thank you for your order. The total is $42.80, and it ships tomorrow.',
    { label: 'receipts' },
  ),
  message(
    'inbox',
    'Amara Diallo',
    'Photos from the site visit',
    'Yesterday',
    'The photos are in the shared folder. The roof on the north side needs a second look.',
    { label: 'work' },
  ),
  message(
    'inbox',
    'Jonas Lindgren',
    'Can we move the call to Thursday?',
    'Yesterday',
    'Tuesday is full for me now. Is Thursday at ten good for you?',
    { unread: true },
  ),
  message(
    'inbox',
    'Hotel Miradouro',
    'Your stay, June 18 to 20',
    'Yesterday',
    'We look forward to your visit. Breakfast is from 07:00 to 10:30 on the terrace.',
    { label: 'travel' },
  ),
  message(
    'inbox',
    'Sofia Marchetti',
    'Budget lines for the third quarter',
    'Mon',
    'I updated the sheet. Travel is 8% below the plan, and software is 3% above it.',
    { label: 'work' },
  ),
  message(
    'inbox',
    'Mei Tanaka',
    'Feedback on the onboarding flow',
    'Mon',
    'Five of the eight testers stopped at the second step. I have ideas for a fix.',
  ),
  message(
    'inbox',
    'City Transit',
    'Receipt for your monthly pass',
    'Sun',
    'Your pass for June is active. The amount of $64.00 was charged to your card.',
    { label: 'receipts' },
  ),
  message(
    'inbox',
    'Ravi Kapoor',
    'Welcome to the platform team',
    'Fri',
    'Good to have you with us. Your first stand-up is on Monday at 09:30.',
    { label: 'work' },
  ),
  message(
    'inbox',
    'Greta Lindholm',
    'Lunch on Friday?',
    'Fri',
    'We go to the new place on the corner at noon. Do you come with us?',
  ),
  message(
    'drafts',
    'Iris Vandermeer',
    'Re: Can we move the call to Thursday?',
    '08:02',
    'Thursday at ten is good for me. I will send a new invitation.',
  ),
  message(
    'sent',
    'Iris Vandermeer',
    'Contract draft: two changes',
    '09:50',
    'I have two changes for clause 7. They are marked in the attached file.',
    { label: 'work' },
  ),
  message(
    'sent',
    'Iris Vandermeer',
    'Booking request for June',
    'Yesterday',
    'Please book one seat to Lisbon on June 18, and the return on June 20.',
    { label: 'travel' },
  ),
  message(
    'archive',
    'Payroll',
    'Your payslip for May',
    'Jun 1',
    'Your payslip for May is ready. You can read it in the staff portal.',
  ),
]
