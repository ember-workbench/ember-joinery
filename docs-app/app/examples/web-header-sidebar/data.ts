import { Receipt, Settings, Users, UsersRound, Wallet } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface NavItem {
  /** The screen it shows: a key of `SCREENS`. */
  id: string
  title: string
  icon: IconNode
}

export interface Screen {
  title: string
  description: string
  /** The text of the empty state, for a screen that has no content yet. */
  empty?: { title: string; description: string }
}

export interface Invoice {
  id: string
  customer: string
  status: string
  issued: string
  due: string
  amount: string
  method: string
}

export const PRODUCT = 'Ledgerline'

export const USER = { name: 'Jonas Okafor', email: 'jonas@ledgerline.example', initials: 'JO' }

export const NAV: { label: string; items: NavItem[] }[] = [
  {
    label: 'Billing',
    items: [
      { id: 'invoices', title: 'Invoices', icon: Receipt },
      { id: 'customers', title: 'Customers', icon: Users },
      { id: 'payouts', title: 'Payouts', icon: Wallet },
    ],
  },
  {
    label: 'Workspace',
    items: [
      { id: 'team', title: 'Team', icon: UsersRound },
      { id: 'settings', title: 'Settings', icon: Settings },
    ],
  },
]

export const SCREENS: Record<string, Screen> = {
  invoices: { title: 'Invoices', description: 'Each invoice you sent in this quarter.' },
  customers: {
    title: 'Customers',
    description: 'The people and companies you bill.',
    empty: {
      title: 'No customers yet',
      description: 'A customer shows here after you send the first invoice.',
    },
  },
  payouts: {
    title: 'Payouts',
    description: 'Money on its way to your bank account.',
    empty: {
      title: 'No payouts yet',
      description: 'Your first payout starts two days after a customer pays.',
    },
  },
  team: {
    title: 'Team',
    description: 'Who can see and send invoices.',
    empty: { title: 'You work alone', description: 'Invite a teammate to share the workspace.' },
  },
  settings: {
    title: 'Settings',
    description: 'Tax, currency and payment methods.',
    empty: {
      title: 'Nothing to configure yet',
      description: 'Settings show here after you connect a bank account.',
    },
  },
}

export const INVOICES: Invoice[] = [
  ['INV-2041', 'Quill & Marrow Studio', 'Open', 'Nov 28', 'Dec 12', '$4,200.00', 'Bank transfer'],
  ['INV-2040', 'Tidewater Dental', 'Paid', 'Nov 27', 'Dec 11', '$1,180.00', 'Card'],
  ['INV-2039', 'Halcyon Bikes', 'Overdue', 'Nov 12', 'Nov 26', '$860.50', 'Card'],
  ['INV-2038', 'Orchard Lane Bakery', 'Open', 'Nov 25', 'Dec 9', '$312.00', 'Direct debit'],
  ['INV-2037', 'Pennant Architects', 'Paid', 'Nov 22', 'Dec 6', '$9,750.00', 'Bank transfer'],
  ['INV-2036', 'Quill Print Works', 'Paid', 'Nov 21', 'Dec 5', '$540.00', 'Card'],
  ['INV-2035', 'Saltmarsh Brewing', 'Draft', 'Nov 20', 'Dec 4', '$2,035.75', 'Bank transfer'],
  ['INV-2034', 'Thistle Yoga', 'Paid', 'Nov 19', 'Dec 3', '$220.00', 'Direct debit'],
  ['INV-2033', 'Umber Films', 'Overdue', 'Nov 5', 'Nov 19', '$6,400.00', 'Bank transfer'],
  ['INV-2032', 'Vesper Flowers', 'Paid', 'Nov 15', 'Nov 29', '$145.20', 'Card'],
  ['INV-2031', 'Wren & Co. Legal', 'Open', 'Nov 14', 'Nov 28', '$3,300.00', 'Bank transfer'],
  ['INV-2030', 'Yarrow Veterinary', 'Paid', 'Nov 13', 'Nov 27', '$780.00', 'Card'],
  ['INV-2029', 'Zephyr Kites', 'Paid', 'Nov 11', 'Nov 25', '$96.00', 'Card'],
  ['INV-2028', 'Ashgrove Joinery', 'Draft', 'Nov 8', 'Nov 22', '$1,915.00', 'Bank transfer'],
  ['INV-2027', 'Bellwether Records', 'Paid', 'Nov 6', 'Nov 20', '$1,260.40', 'Direct debit'],
  ['INV-2026', 'Cinder Pottery', 'Paid', 'Nov 4', 'Nov 18', '$410.00', 'Card'],
].map(([id, customer, status, issued, due, amount, method]) => ({
  id: id!,
  customer: customer!,
  status: status!,
  issued: issued!,
  due: due!,
  amount: amount!,
  method: method!,
}))
