import { ChartBar, CircleHelp, LayoutDashboard, Settings, Truck, Users } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface NavLink {
  /** The screen it shows: a key of `SCREENS`. */
  id: string
  title: string
}

export interface NavItem extends NavLink {
  icon: IconNode
  /** A sub-menu. An item that has one opens it, and shows no screen of its own. */
  items?: NavLink[]
}

export interface NavGroup {
  label: string
  items: NavItem[]
}

export interface Screen {
  title: string
  description: string
  /** The page's main action. */
  action?: string
  /** The text of the empty state, for a screen that has no content yet. */
  empty?: { title: string; description: string }
}

export const PRODUCT = 'Portside'

export const WORKSPACES = [
  { name: 'Portside Logistics', plan: 'Enterprise' },
  { name: 'Coastal Imports', plan: 'Team' },
  { name: 'Portside Labs', plan: 'Free' },
]

export const USER = { name: 'Mara Lindqvist', email: 'mara@portside.example', initials: 'ML' }

export const NAV: NavGroup[] = [
  {
    label: 'Operations',
    items: [
      { id: 'overview', title: 'Overview', icon: LayoutDashboard },
      { id: 'shipments', title: 'Shipments', icon: Truck },
      { id: 'customers', title: 'Customers', icon: Users },
      {
        id: 'reports',
        title: 'Reports',
        icon: ChartBar,
        items: [
          { id: 'delivery-times', title: 'Delivery times' },
          { id: 'carrier-costs', title: 'Carrier costs' },
        ],
      },
    ],
  },
  {
    label: 'Account',
    items: [
      { id: 'settings', title: 'Settings', icon: Settings },
      { id: 'help', title: 'Help', icon: CircleHelp },
    ],
  },
]

export const SCREENS: Record<string, Screen> = {
  overview: { title: 'Overview', description: 'What moves through your docks today.' },
  shipments: {
    title: 'Shipments',
    description: 'Each shipment that is on the road or at a dock.',
    action: 'New shipment',
  },
  customers: {
    title: 'Customers',
    description: 'The companies you ship for.',
    action: 'Add customer',
    empty: {
      title: 'No customers yet',
      description: 'Add your first customer to book shipments for them.',
    },
  },
  'delivery-times': {
    title: 'Delivery times',
    description: 'How long each lane takes, door to door.',
    empty: {
      title: 'No delivery data yet',
      description: 'This report fills in after your first ten deliveries.',
    },
  },
  'carrier-costs': {
    title: 'Carrier costs',
    description: 'What each carrier charges for each lane.',
    empty: {
      title: 'No carrier invoices yet',
      description: 'Connect a carrier account to compare its costs.',
    },
  },
  settings: {
    title: 'Settings',
    description: 'Your workspace, its docks and its people.',
    empty: {
      title: 'Nothing to configure yet',
      description: 'Settings show here after you add a dock.',
    },
  },
  help: {
    title: 'Help',
    description: 'Guides and answers from the support team.',
    empty: { title: 'No open requests', description: 'Your support requests show here.' },
  },
}

/** Each screen the search can go to, in the order of the navigation. */
export const DESTINATIONS: NavLink[] = Object.entries(SCREENS).map(([id, screen]) => ({
  id,
  title: screen.title,
}))

export const STATS = [
  { label: 'In transit', value: '1,284', change: '+4.2%', note: '62 more than last week' },
  { label: 'Delivered today', value: '312', change: '+9.1%', note: '26 docks are open' },
  { label: 'Delayed', value: '17', change: '-12%', note: 'Most are held at customs' },
  { label: 'On-time rate', value: '96.4%', change: '+0.8%', note: 'Over the last 30 days' },
]

export const DOCKS = [
  { dock: 'Dock 1', carrier: 'Northline', window: '06:00 to 08:00', load: '24 pallets' },
  { dock: 'Dock 2', carrier: 'Kestrel Air', window: '07:30 to 08:15', load: '310 parcels' },
  { dock: 'Dock 3', carrier: 'Baywater', window: '09:00 to 11:30', load: '2 containers' },
  { dock: 'Dock 4', carrier: 'Northline', window: '10:00 to 12:00', load: '18 pallets' },
  { dock: 'Dock 5', carrier: 'Ridgeback', window: '13:00 to 14:30', load: '40 pallets' },
  { dock: 'Dock 6', carrier: 'Kestrel Air', window: '15:15 to 16:00', load: '280 parcels' },
  { dock: 'Dock 7', carrier: 'Baywater', window: '16:30 to 19:00', load: '3 containers' },
  { dock: 'Dock 8', carrier: 'Ridgeback', window: '20:00 to 21:30', load: '36 pallets' },
]

export const SHIPMENTS = [
  ['PS-48213', 'Alder & Finch', 'Rotterdam', 'Baywater', 'In transit', 'Dec 4'],
  ['PS-48212', 'Brightwell Foods', 'Hamburg', 'Northline', 'In transit', 'Dec 3'],
  ['PS-48209', 'Copperfield Tools', 'Lyon', 'Ridgeback', 'Delayed', 'Dec 6'],
  ['PS-48207', 'Dunmore Textiles', 'Antwerp', 'Baywater', 'Delivered', 'Dec 1'],
  ['PS-48204', 'Elm Street Books', 'Vienna', 'Kestrel Air', 'In transit', 'Dec 2'],
  ['PS-48201', 'Foxglove Garden', 'Gdansk', 'Northline', 'At dock', 'Dec 5'],
  ['PS-48198', 'Greyfriars Supply', 'Oslo', 'Kestrel Air', 'Delivered', 'Nov 30'],
  ['PS-48196', 'Hollis Ceramics', 'Porto', 'Ridgeback', 'In transit', 'Dec 7'],
  ['PS-48193', 'Ironbridge Parts', 'Milan', 'Ridgeback', 'Delayed', 'Dec 8'],
  ['PS-48190', 'Juniper Home', 'Copenhagen', 'Northline', 'Delivered', 'Nov 29'],
  ['PS-48187', 'Kingsley Optics', 'Prague', 'Kestrel Air', 'At dock', 'Dec 5'],
  ['PS-48185', 'Larkspur Coffee', 'Valencia', 'Baywater', 'In transit', 'Dec 9'],
  ['PS-48182', 'Marlow Cycles', 'Dublin', 'Northline', 'Delivered', 'Nov 28'],
  ['PS-48180', 'Nettle & Rye', 'Helsinki', 'Kestrel Air', 'In transit', 'Dec 4'],
].map(([id, customer, destination, carrier, status, eta]) => ({
  id,
  customer,
  destination,
  carrier,
  status,
  eta,
}))
