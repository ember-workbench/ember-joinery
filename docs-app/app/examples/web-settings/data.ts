import { Bell, CreditCard, KeyRound, User, Users } from 'lucide'

export type SectionId = 'profile' | 'account' | 'notifications' | 'billing' | 'team'

/** The sub-pages of the settings, in the order of the sub-navigation. */
export const SECTIONS = [
  { id: 'profile', label: 'Profile', icon: User, description: 'How other people see you.' },
  { id: 'account', label: 'Account', icon: KeyRound, description: 'Your password and sign-in.' },
  {
    id: 'notifications',
    label: 'Notifications',
    icon: Bell,
    description: 'What Fernbank tells you, and where.',
  },
  {
    id: 'billing',
    label: 'Billing',
    icon: CreditCard,
    description: 'Your plan, your card and your invoices.',
  },
  { id: 'team', label: 'Team', icon: Users, description: 'The people in this workspace.' },
] as const

export const TIME_ZONES = ['Lagos (WAT)', 'London (GMT)', 'New York (EST)', 'Tokyo (JST)']

export const EMAIL_NOTIFICATIONS = [
  { id: 'comments', label: 'Comments', description: 'A reply to one of your threads.', on: true },
  { id: 'mentions', label: 'Mentions', description: 'A person names you in a note.', on: true },
  { id: 'news', label: 'Product news', description: 'One message for each release.', on: false },
]

export const PUSH_NOTIFICATIONS = [
  { id: 'assigned', label: 'Assigned to you', description: 'A task has your name.', on: true },
  { id: 'due', label: 'Due dates', description: 'A task is due in one day.', on: false },
]

export const INVOICES = [
  { id: 'FB-1042', date: 'Nov 1, 2026', amount: '$96.00' },
  { id: 'FB-1031', date: 'Oct 1, 2026', amount: '$96.00' },
  { id: 'FB-1019', date: 'Sep 1, 2026', amount: '$84.00' },
  { id: 'FB-1004', date: 'Aug 1, 2026', amount: '$84.00' },
]

export const MEMBERS = [
  { name: 'Ada Okafor', email: 'ada@fernbank.test', role: 'Owner' },
  { name: 'Grace Lindqvist', email: 'grace@fernbank.test', role: 'Admin' },
  { name: 'Tomás Rivera', email: 'tomas@fernbank.test', role: 'Member' },
  { name: 'Mei Tanaka', email: 'mei@fernbank.test', role: 'Member' },
  { name: 'Jonas Becker', email: 'jonas@fernbank.test', role: 'Member' },
  { name: 'Priya Raman', email: 'priya@fernbank.test', role: 'Guest' },
]
