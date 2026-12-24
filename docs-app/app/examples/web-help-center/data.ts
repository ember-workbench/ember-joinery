import { CreditCard, Plug, Rocket, ShieldCheck, UserRound, Users } from 'lucide'

export const CATEGORIES = [
  {
    id: 'start',
    name: 'Get started',
    icon: Rocket,
    description: 'Make a workspace and write your first plan.',
    articles: [
      'Make a workspace',
      'Write your first plan',
      'Add tasks to a plan',
      'Publish a plan',
      'Install the desktop app',
      'Keyboard shortcuts',
    ],
  },
  {
    id: 'account',
    name: 'Account',
    icon: UserRound,
    description: 'Your profile, your password and your sign-in.',
    articles: [
      'Change your password',
      'Turn on two-factor authentication',
      'Change your email address',
      'Set your time zone',
      'Delete your account',
    ],
  },
  {
    id: 'billing',
    name: 'Billing',
    icon: CreditCard,
    description: 'Plans, seats, cards and receipts.',
    articles: [
      'Compare the plans',
      'Add or remove seats',
      'Change the card on file',
      'Download an invoice',
      'Change the address on an invoice',
      'Cancel a subscription',
    ],
  },
  {
    id: 'team',
    name: 'Team',
    icon: Users,
    description: 'Invite people and set what they can do.',
    articles: [
      'Invite a teammate',
      'Roles and what each can do',
      'Share a plan with a guest',
      'Remove a member',
      'Transfer the ownership of a workspace',
    ],
  },
  {
    id: 'integrations',
    name: 'Integrations',
    icon: Plug,
    description: 'Connect chat, code and calendars.',
    articles: [
      'Post updates to a chat channel',
      'Link a task to a pull request',
      'Show due dates in a calendar',
      'Make an API token',
      'Receive webhooks',
    ],
  },
  {
    id: 'security',
    name: 'Security',
    icon: ShieldCheck,
    description: 'Single sign-on, audit logs and your data.',
    articles: [
      'Set up single sign-on',
      'Read the audit log',
      'Export all your data',
      'Where Fernbank keeps your data',
      'Report a vulnerability',
    ],
  },
]

export type Category = (typeof CATEGORIES)[number]

export const POPULAR = [
  'Write your first plan',
  'Invite a teammate',
  'Change your password',
  'Download an invoice',
  'Set up single sign-on',
  'Keyboard shortcuts',
]

export const QUESTIONS = [
  {
    id: 'free',
    question: 'Is there a free plan?',
    answer: 'Yes. The Starter plan is free for three people and one project, with no time limit.',
  },
  {
    id: 'trial',
    question: 'Can I try the Team plan before I pay?',
    answer: 'Yes. Each new workspace has the Team plan for 14 days. You do not need a card.',
  },
  {
    id: 'guests',
    question: 'Do guests use a seat?',
    answer: 'No. A guest reads and comments on the plans that a member shares, and is free.',
  },
  {
    id: 'export',
    question: 'Can I take my data with me?',
    answer: 'Yes. An owner can export all plans, tasks and comments as one archive at any time.',
  },
  {
    id: 'hours',
    question: 'When does the support team answer?',
    answer: 'On work days, from 08:00 to 18:00 UTC. Most messages get an answer in four hours.',
  },
]

/** Each article whose title has the text, in the order of the categories. */
export function search(query: string): string[] {
  const text = query.trim().toLowerCase()
  if (!text) return []
  return CATEGORIES.flatMap(category => category.articles).filter(title =>
    title.toLowerCase().includes(text),
  )
}
