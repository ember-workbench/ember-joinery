import { Building2, CircleCheck, Handshake, Users } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface NavItem {
  id: string
  title: string
  icon: IconNode
}

export interface Contact {
  id: string
  name: string
  initials: string
  role: string
  company: string
  email: string
  phone: string
  city: string
  /** Who in the team owns the contact. */
  owner: string
  /** The last time the team talked to the contact. */
  lastContact: string
}

export interface Activity {
  when: string
  what: string
}

export const PRODUCT = 'Rolodeck'

export const USER = { name: 'Dana Whitlock', initials: 'DW' }

export const NAV: NavItem[] = [
  { id: 'contacts', title: 'Contacts', icon: Users },
  { id: 'companies', title: 'Companies', icon: Building2 },
  { id: 'deals', title: 'Deals', icon: Handshake },
  { id: 'tasks', title: 'Tasks', icon: CircleCheck },
]

const contact = (
  name: string,
  role: string,
  company: string,
  city: string,
  owner: string,
  lastContact: string,
): Contact => {
  const [first, last] = name.toLowerCase().split(' ') as [string, string]
  const domain = company.toLowerCase().replace(/[^a-z]/g, '')
  return {
    id: `${first}-${last}`,
    name,
    initials: `${first[0]}${last[0]}`.toUpperCase(),
    role,
    company,
    email: `${first}.${last}@${domain}.example`,
    phone: `+1 555 01${String(name.length * 7)
      .padStart(2, '0')
      .slice(0, 2)}`,
    city,
    owner,
    lastContact,
  }
}

export const CONTACTS: Contact[] = [
  contact(
    'Adele Fontaine',
    'Head of Procurement',
    'Marlow Foods',
    'Lyon',
    'Dana Whitlock',
    'Today',
  ),
  contact('Bashir Rahimi', 'Operations Lead', 'Kestrel Air', 'Dubai', 'Owen Park', 'Yesterday'),
  contact(
    'Carmen Ortega',
    'Chief Financial Officer',
    'Vela Energy',
    'Madrid',
    'Dana Whitlock',
    'Jun 3',
  ),
  contact('Dmitri Volkov', 'IT Director', 'Baltic Freight', 'Riga', 'Sara Lind', 'Jun 2'),
  contact('Esther Nakamura', 'Product Manager', 'Tidewater Labs', 'Osaka', 'Owen Park', 'May 30'),
  contact('Farid Mansour', 'Founder', 'Cedar Studio', 'Beirut', 'Dana Whitlock', 'May 29'),
  contact('Greta Lindholm', 'Buyer', 'Nordhaven Retail', 'Malmo', 'Sara Lind', 'May 27'),
  contact('Hugo Carvalho', 'Logistics Manager', 'Atlantica Wines', 'Porto', 'Owen Park', 'May 24'),
  contact('Imani Okeke', 'Head of Sales', 'Savanna Mobile', 'Lagos', 'Dana Whitlock', 'May 22'),
  contact('Jun Park', 'Engineer', 'Hanbit Robotics', 'Busan', 'Sara Lind', 'May 20'),
  contact('Katya Sorokina', 'Legal Counsel', 'Baltic Freight', 'Riga', 'Sara Lind', 'May 17'),
  contact('Leon Fischer', 'Plant Manager', 'Rheinwerk Steel', 'Duisburg', 'Owen Park', 'May 15'),
  contact(
    'Maya Goldberg',
    'Marketing Director',
    'Tidewater Labs',
    'Tel Aviv',
    'Dana Whitlock',
    'May 12',
  ),
  contact('Nikhil Batra', 'Account Manager', 'Kestrel Air', 'Mumbai', 'Owen Park', 'May 9'),
  contact('Oona Makinen', 'Designer', 'Cedar Studio', 'Helsinki', 'Sara Lind', 'May 6'),
  contact('Pablo Reyes', 'Warehouse Lead', 'Marlow Foods', 'Valencia', 'Dana Whitlock', 'May 2'),
]

export const ACTIVITY: Activity[] = [
  { when: 'Jun 4', what: 'Call: talked about the renewal for next year.' },
  { when: 'May 28', what: 'Email: sent the price list and the terms.' },
  { when: 'May 14', what: 'Meeting: showed the new reports to the team.' },
  { when: 'Apr 30', what: 'Note: wants a quote for 40 seats.' },
  { when: 'Apr 11', what: 'Email: first contact through the website form.' },
]
