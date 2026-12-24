import { Gauge, Globe, Settings, UsersRound, Zap } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface NavItem {
  title: string
  icon: IconNode
}

export const PRODUCT = 'Beacon'

export const USER = { name: 'Tomas Ferreira', email: 'tomas@beacon.example', initials: 'TF' }

/** The first link is the current screen, the dashboard. */
export const NAV: { label: string; items: NavItem[] }[] = [
  {
    label: 'Analytics',
    items: [
      { title: 'Dashboard', icon: Gauge },
      { title: 'Visitors', icon: Globe },
      { title: 'Campaigns', icon: Zap },
    ],
  },
  {
    label: 'Workspace',
    items: [
      { title: 'Team', icon: UsersRound },
      { title: 'Settings', icon: Settings },
    ],
  },
]

export const RANGES = [
  { value: '7d', label: 'Last 7 days' },
  { value: '30d', label: 'Last 30 days' },
  { value: '90d', label: 'Last 90 days' },
]

export interface Metric {
  label: string
  value: string
  change: string
  note: string
}

const metrics = (values: string[], changes: string[]): Metric[] =>
  ['Revenue', 'Visitors', 'Sign-ups', 'Conversion'].map((label, index) => ({
    label,
    value: values[index]!,
    change: changes[index]!,
    note: 'Compared with the period before',
  }))

/** The four metrics, for each date range. */
export const METRICS: Record<string, Metric[]> = {
  '7d': metrics(['$11,740', '30,150', '902', '2.99%'], ['+3.1%', '+1.4%', '-0.6%', '-0.1%']),
  '30d': metrics(['$48,290', '128,400', '3,912', '3.05%'], ['+12.4%', '+8.2%', '+5.7%', '+0.2%']),
  '90d': metrics(
    ['$139,820', '371,900', '11,480', '3.09%'],
    ['+21.0%', '+17.5%', '+14.9%', '+0.4%'],
  ),
}

/** Visitors in each of the last 12 weeks. */
export const WEEKS = [
  22100, 24800, 23900, 26400, 27150, 25300, 28900, 30200, 29400, 31800, 33100, 34800,
].map((visitors, index) => ({ week: 37 + index, visitors }))

export const CHANNELS = [
  { name: 'Organic search', share: 41 },
  { name: 'Direct', share: 24 },
  { name: 'Newsletter', share: 15 },
  { name: 'Referrals', share: 11 },
  { name: 'Paid social', share: 9 },
]

export const ACTIVITY = [
  ['Subscription started', 'Marrow Labs', 'Scale', 'Dec 2', '$499.00'],
  ['Invoice paid', 'Tolliver & Reed', 'Team', 'Dec 2', '$149.00'],
  ['Plan upgraded', 'Greenfinch Media', 'Scale', 'Dec 1', '$350.00'],
  ['Trial started', 'Osprey Robotics', 'Trial', 'Dec 1', '$0.00'],
  ['Invoice paid', 'Calder Health', 'Scale', 'Nov 30', '$499.00'],
  ['Subscription cancelled', 'Pike Street Deli', 'Starter', 'Nov 30', '-$29.00'],
  ['Invoice paid', 'Lowland Outfitters', 'Team', 'Nov 29', '$149.00'],
  ['Refund sent', 'Aster Travel', 'Team', 'Nov 29', '-$149.00'],
  ['Trial started', 'Brindle Games', 'Trial', 'Nov 28', '$0.00'],
  ['Plan upgraded', 'Silverline Dental', 'Team', 'Nov 28', '$120.00'],
  ['Invoice paid', 'Harrow Analytics', 'Scale', 'Nov 27', '$499.00'],
  ['Subscription started', 'Mossbank School', 'Starter', 'Nov 27', '$29.00'],
].map(([event, account, plan, date, amount]) => ({ event, account, plan, date, amount }))
