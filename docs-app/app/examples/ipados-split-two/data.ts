import { Archive, Droplets, Flower2, Home, Leaf, Sprout, Star, Sun } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

export interface Collection {
  /** Its name, and the room or the kind that it shows. */
  name: string
  icon: IconNode
}

export interface CollectionGroup {
  label: string
  collections: Collection[]
}

export interface Plant {
  name: string
  species: string
  room: string
  kind: string
  /** The days until the next watering. */
  days: number
  favourite?: boolean
}

export const PRODUCT = 'Greenhouse'

export const GROUPS: CollectionGroup[] = [
  {
    label: 'Library',
    collections: [
      { name: 'All plants', icon: Leaf },
      { name: 'Needs water', icon: Droplets },
      { name: 'Favourites', icon: Star },
      { name: 'Archive', icon: Archive },
    ],
  },
  {
    label: 'Rooms',
    collections: [
      { name: 'Living room', icon: Home },
      { name: 'Kitchen', icon: Home },
      { name: 'Bedroom', icon: Home },
      { name: 'Office', icon: Home },
      { name: 'Balcony', icon: Sun },
    ],
  },
  {
    label: 'Kinds',
    collections: [
      { name: 'Succulents', icon: Sprout },
      { name: 'Herbs', icon: Sprout },
      { name: 'Ferns', icon: Sprout },
      { name: 'Climbers', icon: Sprout },
      { name: 'Flowers', icon: Flower2 },
      { name: 'Trees', icon: Sprout },
      { name: 'Seedlings', icon: Sprout },
    ],
  },
]

export const PLANTS: Plant[] = [
  { name: 'Basil', species: 'Ocimum basilicum', room: 'Kitchen', kind: 'Herbs', days: 0 },
  { name: 'Boston fern', species: 'Nephrolepis exaltata', room: 'Bedroom', kind: 'Ferns', days: 1 },
  { name: 'Chives', species: 'Allium schoenoprasum', room: 'Kitchen', kind: 'Herbs', days: 2 },
  {
    name: 'Fiddle-leaf fig',
    species: 'Ficus lyrata',
    room: 'Living room',
    kind: 'Trees',
    days: 5,
    favourite: true,
  },
  {
    name: 'Golden pothos',
    species: 'Epipremnum aureum',
    room: 'Office',
    kind: 'Climbers',
    days: 3,
  },
  { name: 'Jade plant', species: 'Crassula ovata', room: 'Office', kind: 'Succulents', days: 12 },
  {
    name: 'Lavender',
    species: 'Lavandula angustifolia',
    room: 'Balcony',
    kind: 'Flowers',
    days: 1,
  },
  { name: 'Lemon tree', species: 'Citrus limon', room: 'Balcony', kind: 'Trees', days: 2 },
  {
    name: 'Maidenhair fern',
    species: 'Adiantum raddianum',
    room: 'Bedroom',
    kind: 'Ferns',
    days: 0,
    favourite: true,
  },
  { name: 'Mint', species: 'Mentha spicata', room: 'Kitchen', kind: 'Herbs', days: 1 },
  { name: 'Moth orchid', species: 'Phalaenopsis', room: 'Living room', kind: 'Flowers', days: 6 },
  { name: 'Olive tree', species: 'Olea europaea', room: 'Balcony', kind: 'Trees', days: 4 },
  { name: 'Rosemary', species: 'Salvia rosmarinus', room: 'Balcony', kind: 'Herbs', days: 3 },
  {
    name: 'Snake plant',
    species: 'Dracaena trifasciata',
    room: 'Bedroom',
    kind: 'Succulents',
    days: 14,
  },
  {
    name: 'Swiss cheese plant',
    species: 'Monstera deliciosa',
    room: 'Living room',
    kind: 'Climbers',
    days: 4,
    favourite: true,
  },
  {
    name: 'Tomato seedlings',
    species: 'Solanum lycopersicum',
    room: 'Kitchen',
    kind: 'Seedlings',
    days: 0,
  },
  { name: 'Wax plant', species: 'Hoya carnosa', room: 'Living room', kind: 'Climbers', days: 7 },
  {
    name: 'Zebra haworthia',
    species: 'Haworthiopsis attenuata',
    room: 'Office',
    kind: 'Succulents',
    days: 10,
  },
]

/** The plants that a collection shows. The archive has none. */
export function plantsIn({ name }: Collection): Plant[] {
  return PLANTS.filter(
    plant =>
      name === 'All plants' ||
      (name === 'Needs water' && plant.days <= 1) ||
      (name === 'Favourites' && plant.favourite) ||
      plant.room === name ||
      plant.kind === name,
  )
}

/** When a plant needs water, in words. */
export function watering({ days }: Plant): string {
  if (days === 0) return 'Water today'
  return days === 1 ? 'Water tomorrow' : `Water in ${days} days`
}
