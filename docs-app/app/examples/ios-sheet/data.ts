/** A place: a pin of the map and a row of the sheet. */
export interface Place {
  name: string
  kind: string
  distance: string
  address: string
  /** Where its pin is on the map: the classes of its position, from the top and the start. */
  at: string
}

export const PLACES: Place[] = [
  {
    name: 'Cinder Coffee',
    kind: 'Cafe',
    distance: '120 m',
    address: '14 Mill Lane',
    at: 'top-[12%] start-[18%]',
  },
  {
    name: 'Lantern Books',
    kind: 'Bookshop',
    distance: '210 m',
    address: '3 Chapel Row',
    at: 'top-[8%] start-[62%]',
  },
  {
    name: 'Harbour Bakery',
    kind: 'Bakery',
    distance: '260 m',
    address: '27 Quay Street',
    at: 'top-[22%] start-[40%]',
  },
  {
    name: 'Tidewater Park',
    kind: 'Park',
    distance: '340 m',
    address: 'Marsh Road',
    at: 'top-[30%] start-[74%]',
  },
  {
    name: 'The Copper Kettle',
    kind: 'Restaurant',
    distance: '410 m',
    address: '8 Market Square',
    at: 'top-[38%] start-[12%]',
  },
  {
    name: 'Northline Station',
    kind: 'Train station',
    distance: '480 m',
    address: 'Station Approach',
    at: 'top-[46%] start-[52%]',
  },
  {
    name: 'Glasshouse Gallery',
    kind: 'Gallery',
    distance: '560 m',
    address: '41 Foundry Street',
    at: 'top-[56%] start-[28%]',
  },
  {
    name: 'Orchard Pharmacy',
    kind: 'Pharmacy',
    distance: '640 m',
    address: '5 Orchard Lane',
    at: 'top-[64%] start-[70%]',
  },
  {
    name: 'Saltmarsh Cinema',
    kind: 'Cinema',
    distance: '790 m',
    address: '19 Estuary Road',
    at: 'top-[76%] start-[16%]',
  },
  {
    name: 'Beacon Hill Market',
    kind: 'Market',
    distance: '930 m',
    address: 'Beacon Hill',
    at: 'top-[86%] start-[56%]',
  },
]
