import { CircleCheck, Clock, Flame, Inbox, ShieldAlert, UserRound } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface Queue {
  id: string
  name: string
  icon: IconNode
}

export interface Message {
  from: string
  time: string
  body: string
}

export interface Ticket {
  id: string
  /** The queue that holds it. The inbox shows each open ticket too. */
  queue: string
  customer: string
  initials: string
  subject: string
  time: string
  messages: Message[]
}

export const PRODUCT = 'Relay'

/** The agent who uses the app. */
export const AGENT = 'Noor Haddad'

export const QUEUES: Queue[] = [
  { id: 'inbox', name: 'Inbox', icon: Inbox },
  { id: 'mine', name: 'Assigned to me', icon: UserRound },
  { id: 'urgent', name: 'Urgent', icon: Flame },
  { id: 'waiting', name: 'Waiting', icon: Clock },
  { id: 'solved', name: 'Solved', icon: CircleCheck },
  { id: 'spam', name: 'Spam', icon: ShieldAlert },
]

const thread = (customer: string, time: string, ...bodies: string[]): Message[] =>
  bodies.map((body, index) => ({
    from: index % 2 === 0 ? customer : AGENT,
    time: index === 0 ? time : `${index * 12} min later`,
    body,
  }))

const ticket = (
  id: string,
  queue: string,
  customer: string,
  subject: string,
  time: string,
  ...bodies: string[]
): Ticket => ({
  id,
  queue,
  customer,
  initials: customer
    .split(' ')
    .map(word => word[0])
    .join(''),
  subject,
  time,
  messages: thread(customer, time, ...bodies),
})

export const TICKETS: Ticket[] = [
  ticket(
    'RL-2041',
    'urgent',
    'Tomas Varga',
    'Checkout fails with a saved card',
    '09:12',
    'Our customers get an error when they pay with a saved card. A new card works. It started this morning.',
    'Thank you for the report. I see the errors in your account. Which browser do the customers use?',
    'All of them. We see it on phones and on laptops.',
    'I found the cause: the saved cards from before March need a new token. I started the update for your account.',
    'How long does the update take?',
    'About 20 minutes. I will tell you when it is complete.',
    'It works again. Thank you for the fast answer.',
  ),
  ticket(
    'RL-2040',
    'mine',
    'Ingrid Solberg',
    'Invoice shows the wrong tax rate',
    '08:47',
    'The invoice for May has 25% tax. Our rate is 15%, as on the invoices before.',
    'I can see the difference. The address of your company changed in May. Is the new address correct?',
    'No. Someone on our team changed it in error.',
    'I put the old address back and made a new invoice. You will get it by email in a minute.',
  ),
  ticket(
    'RL-2038',
    'mine',
    'Kwame Mensah',
    'Add a second workspace',
    'Yesterday',
    'We opened an office in Accra. Can we have a second workspace with its own members?',
    'Yes. Your plan includes three workspaces. I can make one for you, or you can add it in Settings.',
    'Please make it. The name is "Accra".',
  ),
  ticket(
    'RL-2037',
    'waiting',
    'Leila Rahimi',
    'Export stops at 10,000 rows',
    'Yesterday',
    'The CSV export has only 10,000 rows. Our table has 48,000.',
    'The export in the browser has that limit. The scheduled export has none. Do you want the steps?',
  ),
  ticket(
    'RL-2035',
    'urgent',
    'Mateo Fuentes',
    'Team cannot sign in after the domain change',
    'Yesterday',
    'We moved to a new email domain. Now nobody can sign in with single sign-on.',
    'The sign-on rule still has the old domain. I can add the new one when you confirm that you own it.',
    'The DNS record is in place.',
    'I see the record. The new domain is active. Ask one person to sign in and tell me the result.',
  ),
  ticket(
    'RL-2033',
    'waiting',
    'Sana Qureshi',
    'Webhook retries',
    'Monday',
    'How many times do you send a webhook again when our server does not answer?',
    'Eight times in 24 hours, with a longer wait each time. Do you need a different schedule?',
  ),
  ticket(
    'RL-2030',
    'mine',
    'Pavel Novak',
    'Change the owner of the account',
    'Monday',
    'Our founder left the company. I must become the owner of the account.',
    'I am sorry, I cannot change the owner from a request by email. The current owner can do it in Settings.',
    'He has no access to his email now.',
    'Then we need a letter from a director of the company. I sent you the form.',
  ),
  ticket(
    'RL-2028',
    'inbox',
    'Aiko Tanaka',
    'Dark mode for the reports',
    'Monday',
    'The reports are always light. Is a dark mode planned?',
  ),
  ticket(
    'RL-2027',
    'inbox',
    'Bruno Carvalho',
    'Question about the yearly plan',
    'Sunday',
    'What is the price for 40 members if we pay for a year?',
  ),
  ticket(
    'RL-2025',
    'inbox',
    'Freya Lindholm',
    'Two-factor code does not arrive',
    'Sunday',
    'I get no code by text message. I tried three times.',
  ),
  ticket(
    'RL-2021',
    'solved',
    'Diego Romero',
    'Refund for a double payment',
    'Last week',
    'We paid for June two times.',
    'You are right. I sent the second payment back. It takes three to five days.',
    'It arrived. Thank you.',
  ),
  ticket(
    'RL-2019',
    'solved',
    'Hana Kim',
    'Import from a spreadsheet',
    'Last week',
    'The import does not accept our file.',
    'The file has two header rows. Remove the first row and try again.',
    'That was the problem.',
  ),
  ticket(
    'RL-2016',
    'solved',
    'Omar Bakr',
    'Remove a member',
    'Last week',
    'How do I remove a member who left?',
    'Open Members, then the menu of that member, then Remove.',
  ),
]

/** The tickets of a queue. The inbox has each ticket that is not solved. */
export function ticketsIn(queue: Queue): Ticket[] {
  return TICKETS.filter(
    candidate =>
      candidate.queue === queue.id || (queue.id === 'inbox' && candidate.queue !== 'solved'),
  )
}
