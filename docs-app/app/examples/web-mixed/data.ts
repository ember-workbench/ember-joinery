import { CreditCard, Folder, Settings, Users } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** A level-2 page: one screen of a section. */
export interface SubPage {
  id: string
  title: string
  description: string
  /** The page's main action. */
  action?: string
  /** The columns and the rows of its table. A page without them shows an empty state. */
  columns?: string[]
  rows?: string[][]
}

/** A level-1 section: a link in the header, and a tab on a phone. */
export interface Section {
  id: string
  title: string
  icon: IconNode
  pages: SubPage[]
}

export const PRODUCT = 'Tallybook'

export const USER = { name: 'Noor Haddad', email: 'noor@tallybook.example', initials: 'NH' }

export const SECTIONS: Section[] = [
  {
    id: 'projects',
    title: 'Projects',
    icon: Folder,
    pages: [
      {
        id: 'all-projects',
        title: 'All projects',
        description: 'Each project that your team can open.',
        action: 'New project',
        columns: ['Project', 'Owner', 'Status', 'Hours', 'Budget'],
        rows: [
          ['Harbour website', 'Noor Haddad', 'Active', '312', '$48,000'],
          ['Mobile checkout', 'Elias Brandt', 'Active', '188', '$31,500'],
          ['Brand refresh', 'Priya Raman', 'Review', '96', '$12,000'],
          ['Data warehouse', 'Tomas Ferreira', 'Active', '540', '$86,000'],
          ['Partner portal', 'Ingrid Solberg', 'On hold', '74', '$22,400'],
          ['Annual report', 'Noor Haddad', 'Review', '41', '$6,800'],
          ['Support widget', 'Kofi Mensah', 'Active', '129', '$18,200'],
          ['Pricing study', 'Priya Raman', 'Done', '63', '$9,500'],
          ['Onboarding emails', 'Elias Brandt', 'Active', '37', '$4,200'],
          ['Search upgrade', 'Tomas Ferreira', 'Active', '205', '$36,000'],
          ['Office move', 'Ingrid Solberg', 'Done', '58', '$14,000'],
          ['Security audit', 'Kofi Mensah', 'Review', '112', '$27,300'],
          ['Podcast season 2', 'Noor Haddad', 'On hold', '19', '$3,600'],
          ['Customer survey', 'Priya Raman', 'Active', '45', '$5,900'],
        ],
      },
      {
        id: 'archived',
        title: 'Archived',
        description: 'Projects that your team closed.',
        columns: ['Project', 'Owner', 'Closed', 'Hours'],
        rows: [
          ['Spring campaign', 'Priya Raman', 'Mar 28', '164'],
          ['Legacy import', 'Tomas Ferreira', 'Feb 11', '302'],
          ['Trade fair stand', 'Ingrid Solberg', 'Jan 19', '88'],
        ],
      },
      {
        id: 'templates',
        title: 'Templates',
        description: 'Start a project from a template.',
        action: 'New template',
      },
    ],
  },
  {
    id: 'billing',
    title: 'Billing',
    icon: CreditCard,
    pages: [
      {
        id: 'invoices',
        title: 'Invoices',
        description: 'The invoices that Tallybook sent to you.',
        columns: ['Invoice', 'Period', 'Status', 'Amount'],
        rows: [
          ['TB-0612', 'June', 'Due', '$420.00'],
          ['TB-0511', 'May', 'Paid', '$420.00'],
          ['TB-0410', 'April', 'Paid', '$396.00'],
          ['TB-0309', 'March', 'Paid', '$396.00'],
          ['TB-0208', 'February', 'Paid', '$372.00'],
          ['TB-0107', 'January', 'Paid', '$372.00'],
        ],
      },
      {
        id: 'payment-methods',
        title: 'Payment methods',
        description: 'The cards and accounts that pay your invoices.',
        action: 'Add method',
      },
      { id: 'plans', title: 'Plans', description: 'Your plan and its limits.' },
    ],
  },
  {
    id: 'team',
    title: 'Team',
    icon: Users,
    pages: [
      {
        id: 'members',
        title: 'Members',
        description: 'The people in your workspace.',
        action: 'Invite member',
        columns: ['Name', 'Role', 'Last active'],
        rows: [
          ['Noor Haddad', 'Owner', 'Today'],
          ['Elias Brandt', 'Admin', 'Today'],
          ['Priya Raman', 'Member', 'Yesterday'],
          ['Tomas Ferreira', 'Member', 'Today'],
          ['Ingrid Solberg', 'Member', '3 days ago'],
          ['Kofi Mensah', 'Guest', 'Last week'],
        ],
      },
      { id: 'roles', title: 'Roles', description: 'What each role can do.' },
      {
        id: 'invitations',
        title: 'Invitations',
        description: 'Invitations that wait for a reply.',
      },
    ],
  },
  {
    id: 'settings',
    title: 'Settings',
    icon: Settings,
    pages: [
      { id: 'general', title: 'General', description: 'The name and the locale of the workspace.' },
      { id: 'security', title: 'Security', description: 'Sign-in rules for your team.' },
      {
        id: 'integrations',
        title: 'Integrations',
        description: 'The tools that Tallybook talks to.',
      },
    ],
  },
]
