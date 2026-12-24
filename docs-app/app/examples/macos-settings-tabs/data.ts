import { Palette, Settings, SlidersHorizontal, Users } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** One pane of the settings window: a tab in the toolbar. */
export interface Pane {
  id: string
  title: string
  icon: IconNode
}

export const PANES: Pane[] = [
  { id: 'general', title: 'General', icon: Settings },
  { id: 'appearance', title: 'Appearance', icon: Palette },
  { id: 'accounts', title: 'Accounts', icon: Users },
  { id: 'advanced', title: 'Advanced', icon: SlidersHorizontal },
]

export interface Option {
  value: string
  label: string
}

export const LANGUAGES: Option[] = [
  { value: 'en', label: 'English' },
  { value: 'nl', label: 'Dutch' },
  { value: 'pl', label: 'Polish' },
  { value: 'ko', label: 'Korean' },
]

export const WEEK_STARTS: Option[] = [
  { value: 'monday', label: 'Monday' },
  { value: 'saturday', label: 'Saturday' },
  { value: 'sunday', label: 'Sunday' },
]

export const THEMES: Option[] = [
  { value: 'system', label: 'Same as the system' },
  { value: 'light', label: 'Light' },
  { value: 'dark', label: 'Dark' },
]

export const ACCENTS: Option[] = [
  { value: 'blue', label: 'Blue' },
  { value: 'green', label: 'Green' },
  { value: 'orange', label: 'Orange' },
  { value: 'violet', label: 'Violet' },
]

export const TEXT_SIZES: Option[] = [
  { value: 'small', label: 'Small' },
  { value: 'medium', label: 'Medium' },
  { value: 'large', label: 'Large' },
]

export interface Account {
  id: string
  name: string
  email: string
  kind: string
}

export const ACCOUNTS: Account[] = [
  { id: 'work', name: 'Mina Okafor', email: 'mina@portside.example', kind: 'Work' },
  { id: 'home', name: 'Mina Okafor', email: 'mina.okafor@mail.example', kind: 'Personal' },
  { id: 'team', name: 'Harbour office', email: 'office@portside.example', kind: 'Shared' },
]
