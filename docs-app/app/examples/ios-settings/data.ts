/** A setting with one value from a list: a row that pushes a screen with the list. */
export interface Choice {
  id: string
  title: string
  options: string[]
  /** The note below the list. */
  note: string
}

/** A setting that is on or off: a row with a switch. */
export interface Toggle {
  id: string
  title: string
}

export const ACCOUNT = {
  name: 'Nadia Rahman',
  email: 'nadia@fernway.example',
  initials: 'NR',
  plan: 'Fernway Notes Plus',
}

export const CHOICES: Choice[] = [
  {
    id: 'appearance',
    title: 'Appearance',
    options: ['System', 'Light', 'Dark'],
    note: 'System uses the setting of the device.',
  },
  {
    id: 'language',
    title: 'Language',
    options: [
      'English',
      'Dansk',
      'Deutsch',
      'Español',
      'Français',
      'Italiano',
      'Nederlands',
      'Norsk',
      'Polski',
      'Português',
      'Suomi',
      'Svenska',
      'Türkçe',
    ],
    note: 'The app starts again when you change the language.',
  },
  {
    id: 'text-size',
    title: 'Text size',
    options: ['Small', 'Medium', 'Large', 'Extra large'],
    note: 'The size applies to notes, not to the menus.',
  },
]

export const NOTIFICATIONS: Toggle[] = [
  { id: 'push', title: 'Push notifications' },
  { id: 'summary', title: 'Email summary' },
  { id: 'sounds', title: 'Sounds' },
]

export const PRIVACY: Toggle[] = [
  { id: 'usage', title: 'Share usage data' },
  { id: 'lock', title: 'Lock with a passcode' },
]

/** The values at the start, by the id of the setting. */
export const VALUES: Record<string, string> = {
  appearance: 'System',
  language: 'English',
  'text-size': 'Medium',
}

/** The settings that are on at the start. */
export const ON = ['push', 'sounds', 'lock']

export const NOTES = 128
export const VERSION = '3.8.1'
