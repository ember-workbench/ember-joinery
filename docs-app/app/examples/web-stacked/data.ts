export interface NavLink {
  /** The screen it shows: a key of `SCREENS`. */
  id: string
  title: string
}

export interface Screen {
  title: string
  description: string
  /** The text of the empty state, for a screen that has no content yet. */
  empty?: { title: string; description: string }
}

export const PRODUCT = 'Fernway'

export const USER = { name: 'Priya Raman', email: 'priya@fernway.example', initials: 'PR' }

export const LINKS: NavLink[] = [
  { id: 'home', title: 'Home' },
  { id: 'projects', title: 'Projects' },
  { id: 'team', title: 'Team' },
  { id: 'billing', title: 'Billing' },
]

export const SCREENS: Record<string, Screen> = {
  home: { title: 'Home', description: 'The projects your studio works on this month.' },
  projects: {
    title: 'Projects',
    description: 'Each project, open or closed.',
    empty: {
      title: 'No archived projects',
      description: 'A project moves here after you close it.',
    },
  },
  team: {
    title: 'Team',
    description: 'The people in your studio.',
    empty: {
      title: 'No teammates yet',
      description: 'Invite a teammate to share your projects.',
    },
  },
  billing: {
    title: 'Billing',
    description: 'Your plan and your invoices.',
    empty: {
      title: 'No invoices yet',
      description: 'Your first invoice shows here at the end of the trial.',
    },
  },
}

export const FOOTER_LINKS = ['Privacy', 'Terms', 'Status']

export const PROJECTS = [
  ['Harbour Museum wayfinding', 'City of Brell', 'On track', 18, 30, 'Dec 19'],
  ['Annual report 2026', 'Tamsin Energy', 'At risk', 9, 42, 'Dec 12'],
  ['Packaging refresh', 'Oat & Ember', 'On track', 27, 31, 'Dec 5'],
  ['Mobile app onboarding', 'Lumen Bank', 'On track', 12, 24, 'Jan 16'],
  ['Brand guidelines', 'Sparrow Cycles', 'In review', 40, 44, 'Dec 9'],
  ['Conference identity', 'Northern Type Society', 'On track', 6, 28, 'Feb 2'],
  ['Menu and signage', 'Cafe Linden', 'In review', 15, 16, 'Dec 4'],
  ['Product photography', 'Wickerwork Home', 'At risk', 3, 20, 'Dec 22'],
  ['Website redesign', 'Atlas Physiotherapy', 'On track', 21, 36, 'Jan 30'],
].map(([name, client, status, done, tasks, due]) => ({ name, client, status, done, tasks, due }))
