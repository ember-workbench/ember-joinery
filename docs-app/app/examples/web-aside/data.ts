import { ChartBar, Package, ShoppingCart, Truck } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface NavItem {
  id: string
  title: string
  icon: IconNode
}

/** A purchase order: one row of the table. */
export interface Order {
  id: string
  supplier: string
  items: number
  total: string
  /** A value of `STATUSES`. */
  status: string
  placed: string
  expected: string
  buyer: string
  warehouse: string
}

export interface Activity {
  when: string
  what: string
}

export const PRODUCT = 'Stockroom'

export const NAV: NavItem[] = [
  { id: 'orders', title: 'Orders', icon: ShoppingCart },
  { id: 'suppliers', title: 'Suppliers', icon: Truck },
  { id: 'products', title: 'Products', icon: Package },
  { id: 'reports', title: 'Reports', icon: ChartBar },
]

export const STATUSES = [
  { value: 'draft', label: 'Draft' },
  { value: 'ordered', label: 'Ordered' },
  { value: 'shipped', label: 'Shipped' },
  { value: 'received', label: 'Received' },
]

const order = (
  id: number,
  supplier: string,
  items: number,
  total: string,
  status: string,
  placed: string,
  expected: string,
  buyer: string,
  warehouse: string,
): Order => ({ id: `PO-${id}`, supplier, items, total, status, placed, expected, buyer, warehouse })

export const ORDERS: Order[] = [
  order(
    3184,
    'Marlow Foods',
    24,
    '$3,912.00',
    'ordered',
    'Jun 4',
    'Jun 11',
    'Tessa Bloom',
    'North',
  ),
  order(3183, 'Baltic Freight', 6, '$1,140.50', 'shipped', 'Jun 3', 'Jun 9', 'Arun Sethi', 'North'),
  order(3182, 'Cedar Studio', 12, '$684.00', 'draft', 'Jun 3', 'Jun 17', 'Tessa Bloom', 'East'),
  order(
    3181,
    'Rheinwerk Steel',
    40,
    '$12,480.00',
    'ordered',
    'Jun 2',
    'Jun 20',
    'Milan Kovac',
    'Port',
  ),
  order(
    3180,
    'Atlantica Wines',
    18,
    '$2,214.00',
    'received',
    'May 30',
    'Jun 5',
    'Arun Sethi',
    'East',
  ),
  order(
    3179,
    'Nordhaven Retail',
    9,
    '$798.30',
    'shipped',
    'May 29',
    'Jun 6',
    'Tessa Bloom',
    'North',
  ),
  order(
    3178,
    'Hanbit Robotics',
    3,
    '$8,950.00',
    'ordered',
    'May 28',
    'Jun 25',
    'Milan Kovac',
    'Port',
  ),
  order(
    3177,
    'Marlow Foods',
    30,
    '$4,470.00',
    'received',
    'May 27',
    'Jun 3',
    'Tessa Bloom',
    'North',
  ),
  order(3176, 'Vela Energy', 2, '$1,300.00', 'received', 'May 24', 'May 31', 'Arun Sethi', 'East'),
  order(
    3175,
    'Tidewater Labs',
    15,
    '$2,025.00',
    'shipped',
    'May 23',
    'Jun 7',
    'Milan Kovac',
    'Port',
  ),
  order(
    3174,
    'Savanna Mobile',
    60,
    '$5,340.00',
    'received',
    'May 21',
    'May 30',
    'Tessa Bloom',
    'North',
  ),
  order(3173, 'Kestrel Air', 4, '$412.00', 'draft', 'May 20', 'Jun 14', 'Arun Sethi', 'East'),
  order(
    3172,
    'Baltic Freight',
    11,
    '$1,958.00',
    'received',
    'May 17',
    'May 27',
    'Milan Kovac',
    'Port',
  ),
  order(3171, 'Cedar Studio', 7, '$399.00', 'received', 'May 15', 'May 24', 'Tessa Bloom', 'East'),
  order(
    3170,
    'Rheinwerk Steel',
    22,
    '$6,864.00',
    'received',
    'May 13',
    'May 29',
    'Milan Kovac',
    'Port',
  ),
  order(
    3169,
    'Atlantica Wines',
    36,
    '$4,428.00',
    'received',
    'May 10',
    'May 20',
    'Arun Sethi',
    'East',
  ),
]

export const ACTIVITY: Activity[] = [
  { when: 'Jun 4, 14:10', what: 'Tessa Bloom sent the order to the supplier.' },
  { when: 'Jun 4, 11:32', what: 'Milan Kovac approved the order.' },
  { when: 'Jun 3, 16:05', what: 'Tessa Bloom added 4 items.' },
  { when: 'Jun 3, 09:48', what: 'Tessa Bloom made the draft.' },
]
