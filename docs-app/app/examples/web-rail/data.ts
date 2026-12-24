import {
  Archive,
  Bell,
  Calendar,
  CalendarClock,
  CalendarDays,
  Clock,
  File,
  Folder,
  Inbox,
  Mail,
  MailPlus,
  Palette,
  Send,
  Settings,
  Share2,
  Trash2,
  User,
} from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** One row of a view: a message, an event, a file or a setting. */
export interface Row {
  title: string
  detail: string
  meta: string
}

/** A second-tier destination: one screen of an app. */
export interface View {
  id: string
  title: string
  icon: IconNode
  description: string
  rows: Row[]
}

/** A first-tier app: an icon in the rail, and a tab on a phone. */
export interface RailApp {
  id: string
  title: string
  icon: IconNode
  /** The app's main action, in the header. */
  action: string
  views: View[]
}

export const PRODUCT = 'Northwind Suite'

export const APPS: RailApp[] = [
  {
    id: 'mail',
    title: 'Mail',
    icon: Mail,
    action: 'New message',
    views: [
      {
        id: 'inbox',
        title: 'Inbox',
        icon: Inbox,
        description: 'Messages that wait for you.',
        rows: [
          { title: 'Hana Okafor', detail: 'Contract draft for review', meta: '09:42' },
          { title: 'Lukas Meyer', detail: 'Minutes of the Monday meeting', meta: '09:10' },
          { title: 'Freight desk', detail: 'Your booking NW-2291 is confirmed', meta: '08:55' },
          { title: 'Amara Diallo', detail: 'Photos from the site visit', meta: '08:31' },
          {
            title: 'Jonas Lindgren',
            detail: 'Can we move the call to Thursday?',
            meta: 'Yesterday',
          },
          { title: 'Payroll', detail: 'Your payslip for May is ready', meta: 'Yesterday' },
          {
            title: 'Sofia Marchetti',
            detail: 'Budget lines for the third quarter',
            meta: 'Yesterday',
          },
          { title: 'Ravi Kapoor', detail: 'Welcome to the platform team', meta: 'Mon' },
          { title: 'Travel desk', detail: 'Itinerary: Lisbon, June 18 to 20', meta: 'Mon' },
          { title: 'Mei Tanaka', detail: 'Feedback on the onboarding flow', meta: 'Mon' },
          { title: 'Hana Okafor', detail: 'Lunch on Friday?', meta: 'Sun' },
          { title: 'IT support', detail: 'Your laptop is ready for collection', meta: 'Fri' },
          { title: 'Lukas Meyer', detail: 'Draft agenda for the offsite', meta: 'Fri' },
          { title: 'Amara Diallo', detail: 'Supplier list, version 3', meta: 'Thu' },
        ],
      },
      {
        id: 'drafts',
        title: 'Drafts',
        icon: MailPlus,
        description: 'Messages that you did not send yet.',
        rows: [
          { title: 'To: Jonas Lindgren', detail: 'Thursday is good for me', meta: '08:02' },
          { title: 'To: Sofia Marchetti', detail: 'Notes on the budget lines', meta: 'Mon' },
        ],
      },
      {
        id: 'sent',
        title: 'Sent',
        icon: Send,
        description: 'Messages that you sent.',
        rows: [
          { title: 'To: Hana Okafor', detail: 'Contract draft: two changes', meta: '09:50' },
          { title: 'To: Freight desk', detail: 'Booking request for June', meta: 'Yesterday' },
          { title: 'To: Mei Tanaka', detail: 'Thank you for the feedback', meta: 'Mon' },
        ],
      },
      {
        id: 'archive',
        title: 'Archive',
        icon: Archive,
        description: 'Messages that you keep.',
        rows: [],
      },
    ],
  },
  {
    id: 'calendar',
    title: 'Calendar',
    icon: Calendar,
    action: 'New event',
    views: [
      {
        id: 'today',
        title: 'Today',
        icon: Clock,
        description: 'Your events for today.',
        rows: [
          { title: 'Stand-up', detail: 'Platform team, room Fjord', meta: '09:30' },
          { title: 'Contract review', detail: 'With Hana Okafor', meta: '11:00' },
          { title: 'Lunch', detail: 'Canteen', meta: '12:30' },
          { title: 'Supplier call', detail: 'With Amara Diallo', meta: '14:00' },
          { title: 'Planning', detail: 'Third quarter budget', meta: '16:00' },
        ],
      },
      {
        id: 'week',
        title: 'This week',
        icon: CalendarDays,
        description: 'Your events from Monday to Friday.',
        rows: [
          { title: 'Offsite preparation', detail: 'With Lukas Meyer', meta: 'Wed' },
          { title: 'Call with Jonas Lindgren', detail: 'Moved from Tuesday', meta: 'Thu' },
          { title: 'Team lunch', detail: 'The place on the corner', meta: 'Fri' },
        ],
      },
      {
        id: 'invitations',
        title: 'Invitations',
        icon: CalendarClock,
        description: 'Events that wait for your reply.',
        rows: [{ title: 'Quarterly review', detail: 'From Sofia Marchetti', meta: 'Jun 24' }],
      },
    ],
  },
  {
    id: 'files',
    title: 'Files',
    icon: Folder,
    action: 'Upload',
    views: [
      {
        id: 'recent',
        title: 'Recent',
        icon: File,
        description: 'Files that you opened last.',
        rows: [
          { title: 'Contract draft.docx', detail: 'Edited by Hana Okafor', meta: '48 KB' },
          { title: 'Budget Q3.xlsx', detail: 'Edited by Sofia Marchetti', meta: '212 KB' },
          { title: 'Site visit.zip', detail: 'Added by Amara Diallo', meta: '86 MB' },
          { title: 'Onboarding flow.pdf', detail: 'Edited by Mei Tanaka', meta: '1.4 MB' },
          { title: 'Supplier list v3.csv', detail: 'Added by Amara Diallo', meta: '19 KB' },
        ],
      },
      {
        id: 'shared',
        title: 'Shared with me',
        icon: Share2,
        description: 'Files that other people shared.',
        rows: [
          { title: 'Offsite agenda.docx', detail: 'From Lukas Meyer', meta: '31 KB' },
          { title: 'Itinerary Lisbon.pdf', detail: 'From the travel desk', meta: '220 KB' },
        ],
      },
      {
        id: 'trash',
        title: 'Trash',
        icon: Trash2,
        description: 'Files that you deleted in the last 30 days.',
        rows: [],
      },
    ],
  },
  {
    id: 'settings',
    title: 'Settings',
    icon: Settings,
    action: 'Save',
    views: [
      {
        id: 'profile',
        title: 'Profile',
        icon: User,
        description: 'Your name and your contact details.',
        rows: [
          { title: 'Name', detail: 'Shown on your messages', meta: 'Erik Nystrom' },
          { title: 'Email', detail: 'Your sign-in address', meta: 'erik@northwind.example' },
          { title: 'Time zone', detail: 'For your calendar', meta: 'Europe/Stockholm' },
        ],
      },
      {
        id: 'notifications',
        title: 'Notifications',
        icon: Bell,
        description: 'When the suite tells you about new items.',
        rows: [
          { title: 'New mail', detail: 'A banner and a sound', meta: 'On' },
          { title: 'Event reminders', detail: '10 minutes before', meta: 'On' },
          { title: 'File comments', detail: 'A daily summary', meta: 'Off' },
        ],
      },
      {
        id: 'appearance',
        title: 'Appearance',
        icon: Palette,
        description: 'The theme and the density of the suite.',
        rows: [
          { title: 'Theme', detail: 'Follows your system', meta: 'Auto' },
          { title: 'Density', detail: 'The height of each row', meta: 'Comfortable' },
        ],
      },
    ],
  },
]
