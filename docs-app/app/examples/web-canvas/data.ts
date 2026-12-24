import { Filter, Hand, MessageSquare, MousePointer2, Plus } from 'lucide'

export const COLUMNS = [
  { id: 'backlog', name: 'Backlog' },
  { id: 'progress', name: 'In progress' },
  { id: 'review', name: 'In review' },
  { id: 'done', name: 'Done' },
] as const

export type ColumnId = (typeof COLUMNS)[number]['id']

export interface BoardCard {
  id: number
  title: string
  tag: string
  owner: string
  column: ColumnId
}

const card = (id: number, column: ColumnId, title: string, tag: string, owner: string) => ({
  id,
  column,
  title,
  tag,
  owner,
})

export const CARDS: BoardCard[] = [
  card(1, 'backlog', 'Draft the launch post', 'Marketing', 'Grace'),
  card(2, 'backlog', 'Record the product tour', 'Marketing', 'Mei'),
  card(3, 'backlog', 'Price the Business plan', 'Finance', 'Jonas'),
  card(4, 'backlog', 'Translate the onboarding emails', 'Content', 'Priya'),
  card(5, 'backlog', 'Plan the partner webinar', 'Marketing', 'Grace'),
  card(6, 'backlog', 'Audit the help center', 'Support', 'Tomás'),
  card(7, 'backlog', 'Write the changelog', 'Content', 'Ada'),
  card(8, 'backlog', 'Book the press calls', 'Marketing', 'Mei'),
  card(9, 'backlog', 'Update the status page copy', 'Support', 'Tomás'),
  card(10, 'backlog', 'Collect three customer quotes', 'Sales', 'Jonas'),
  card(11, 'progress', 'Build the import from CSV', 'Engineering', 'Ada'),
  card(12, 'progress', 'Design the empty states', 'Design', 'Priya'),
  card(13, 'progress', 'Set the rate limits', 'Engineering', 'Jonas'),
  card(14, 'progress', 'Load test the sync service', 'Engineering', 'Tomás'),
  card(15, 'review', 'Single sign-on with SAML', 'Engineering', 'Ada'),
  card(16, 'review', 'New pricing page', 'Design', 'Mei'),
  card(17, 'review', 'Security questionnaire', 'Sales', 'Grace'),
  card(18, 'done', 'Pick the launch date', 'Marketing', 'Grace'),
  card(19, 'done', 'Migrate the billing data', 'Engineering', 'Jonas'),
  card(20, 'done', 'Name the release', 'Content', 'Ada'),
]

/** The tools of the floating toolbar. One is current at a time. */
export const TOOLS = [
  { id: 'select', label: 'Select', icon: MousePointer2 },
  { id: 'pan', label: 'Pan', icon: Hand },
  { id: 'add', label: 'Add card', icon: Plus },
  { id: 'comment', label: 'Comment', icon: MessageSquare },
  { id: 'filter', label: 'Filter', icon: Filter },
] as const

export type ToolId = (typeof TOOLS)[number]['id']
