import { Archive, File, Flag, Inbox, Send, Trash2 } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface Mailbox {
  id: string
  title: string
  icon: IconNode
}

export interface Message {
  id: string
  /** The id of its mailbox. */
  mailbox: string
  from: string
  address: string
  subject: string
  date: string
  flagged?: boolean
  /** The paragraphs of its text. The list shows the first one. */
  body: string[]
}

export const MAILBOXES: Mailbox[] = [
  { id: 'inbox', title: 'Inbox', icon: Inbox },
  { id: 'flagged', title: 'Flagged', icon: Flag },
  { id: 'drafts', title: 'Drafts', icon: File },
  { id: 'sent', title: 'Sent', icon: Send },
  { id: 'archive', title: 'Archive', icon: Archive },
  { id: 'bin', title: 'Bin', icon: Trash2 },
]

const CLOSE = 'Tell me if something is not clear, and I will call you before the end of the day.'

/** A sample message. Each one has three paragraphs, so the detail has text to scroll. */
function message(
  id: string,
  mailbox: string,
  from: string,
  subject: string,
  date: string,
  first: string,
  second: string,
  flagged = false,
): Message {
  const address = `${from.toLowerCase().replace(/[^a-z]+/g, '.')}@portside.example`
  return { id, mailbox, from, address, subject, date, flagged, body: [first, second, CLOSE] }
}

export const MESSAGES: Message[] = [
  message(
    'm1',
    'inbox',
    'Mina Okafor',
    'Harbour schedule for week 24',
    '09:42',
    'The schedule for week 24 is attached. Berth 3 is closed on Tuesday for the crane inspection.',
    'Two vessels move to berth 5. Their agents have the new times, and the gate knows about it.',
    true,
  ),
  message(
    'm2',
    'inbox',
    'Northwind Freight',
    'Invoice 2041 is due',
    '09:10',
    'Invoice 2041 for 4,280.00 is due on 21 June. You can pay by transfer or by card.',
    'The invoice covers 14 shipments from May. The list of the shipments is on the second page.',
  ),
  message(
    'm3',
    'inbox',
    'Jonas Weber',
    'Customs hold on container 7731',
    '08:31',
    'Customs holds container 7731 for a document check. They need the certificate of origin.',
    'I asked the shipper for a copy. If it comes before noon, the container can leave tomorrow.',
    true,
  ),
  message(
    'm4',
    'inbox',
    'Priya Raman',
    'Notes from the carrier review',
    'Yesterday',
    'Here are my notes from the review. The on-time rate of the two rail carriers went up to 94%.',
    'The road carrier is at 81%, which is below the contract. We meet them again on the 28th.',
  ),
  message(
    'm5',
    'inbox',
    'Tomas Lind',
    'New driver accounts',
    'Yesterday',
    'Six new drivers start on Monday. Each one needs an account and a badge for the east gate.',
    'Their names and licence numbers are in the sheet. I will do the safety briefing at 07:30.',
  ),
  message(
    'm6',
    'inbox',
    'Coastal Imports',
    'Change of delivery address',
    'Yesterday',
    'From 1 July our warehouse is at 18 Quay Road. Please send each delivery there from that date.',
    'The opening hours do not change. The old site accepts no deliveries after 30 June.',
  ),
  message(
    'm7',
    'inbox',
    'Mina Okafor',
    'Night shift cover on Friday',
    'Monday',
    'Dario is away on Friday night. Can you cover the first half of the shift, until 02:00?',
    'Lena takes the second half. I will change the roster when you say yes.',
  ),
  message(
    'm8',
    'inbox',
    'Port Authority',
    'Planned power cut in zone C',
    'Monday',
    'The power in zone C is off on 19 June from 05:00 to 07:00 for work on the substation.',
    'The reefer plugs in rows 40 to 48 have no power in that time. Move sensitive cargo before.',
  ),
  message(
    'm9',
    'inbox',
    'Elif Demir',
    'Photos of the damaged pallets',
    'Sunday',
    'The photos of the three damaged pallets are attached. The damage is on the lower layer.',
    'The carrier accepted the claim form. Their inspector comes on Wednesday at 10:00.',
  ),
  message(
    'm10',
    'inbox',
    'Jonas Weber',
    'Rail slots for July',
    'Saturday',
    'We have 22 rail slots for July, four more than in June. The Thursday train is now daily.',
    'Tell me by Friday which customers get the new slots, so that I can confirm them.',
  ),
  message(
    'm11',
    'inbox',
    'Northwind Freight',
    'Rate card for the third quarter',
    '12 June',
    'The rate card for July to September is attached. The fuel surcharge goes down to 6.5%.',
    'The rates for the northern lanes do not change. The new card applies from 1 July.',
  ),
  message(
    'm12',
    'inbox',
    'Priya Raman',
    'Lunch on Thursday',
    '11 June',
    'We go to the place by the ferry on Thursday at 12:30. Do you come with us?',
    'Tomas and Elif are in. I will book a table for six, so there is room for you.',
  ),
  message(
    'm13',
    'drafts',
    'You',
    'Answer to the customs office',
    'Yesterday',
    'Thank you for the notice. The certificate of origin for container 7731 is attached.',
    'Please tell us when the hold ends, so that we can book the transport.',
  ),
  message(
    'm14',
    'sent',
    'You',
    'Roster for week 24',
    'Monday',
    'The roster for week 24 is attached. Friday night is not final yet.',
    'Please check your shifts and tell me about a problem before Wednesday.',
  ),
  message(
    'm15',
    'sent',
    'You',
    'Question about the fuel surcharge',
    '12 June',
    'Does the new fuel surcharge apply to shipments that we booked in June?',
    'We have 31 open bookings, so the answer changes our forecast.',
  ),
  message(
    'm16',
    'sent',
    'You',
    'Gate badges for six drivers',
    '10 June',
    'Please make six badges for the east gate. The names are in the sheet from Tomas.',
    'The drivers start on Monday at 07:30.',
  ),
  message(
    'm17',
    'archive',
    'Port Authority',
    'Results of the safety audit',
    '2 June',
    'The audit found no serious problem. Two fire doors in shed 4 need new closers.',
    'We check the doors again in September.',
  ),
  message(
    'm18',
    'bin',
    'Dockside Supplies',
    'Summer offer on pallet wrap',
    '30 May',
    'This month you get 15% off each order of pallet wrap of more than 40 rolls.',
    'The offer ends on 30 June.',
  ),
]
