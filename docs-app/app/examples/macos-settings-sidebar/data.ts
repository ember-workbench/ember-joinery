import {
  Bell,
  Download,
  HardDrive,
  Keyboard,
  Lock,
  Palette,
  Settings,
  Users,
  Volume2,
  Wifi,
} from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** One row of a pane: a switch, a choice from a list, or a value to read. */
export interface SettingsRow {
  id: string
  label: string
  kind: 'switch' | 'select' | 'value'
  /** The value at the start: a boolean for a switch, the option or the text for the others. */
  value: boolean | string
  options?: string[]
}

export interface SettingsGroup {
  label: string
  rows: SettingsRow[]
}

export interface SettingsPane {
  id: string
  title: string
  icon: IconNode
  /** The colour of the icon's tile: decoration only. */
  tint: string
  groups: SettingsGroup[]
}

const toggle = (id: string, label: string, value = false): SettingsRow => ({
  id,
  label,
  kind: 'switch',
  value,
})

const choice = (id: string, label: string, options: string[]): SettingsRow => ({
  id,
  label,
  kind: 'select',
  value: options[0]!,
  options,
})

const info = (id: string, label: string, value: string): SettingsRow => ({
  id,
  label,
  kind: 'value',
  value,
})

export const PANES: SettingsPane[] = [
  {
    id: 'general',
    title: 'General',
    icon: Settings,
    tint: 'bg-slate-600',
    groups: [
      {
        label: 'Startup',
        rows: [
          toggle('general-login', 'Open at login', true),
          toggle('general-menu-bar', 'Show in the menu bar'),
          choice('general-view', 'Default view', ['Overview', 'Shipments', 'Schedule']),
        ],
      },
      {
        label: 'Language and region',
        rows: [
          choice('general-language', 'Language', ['English', 'Dutch', 'Polish', 'Korean']),
          choice('general-region', 'Region', ['Netherlands', 'Poland', 'South Korea', 'Ireland']),
          choice('general-week', 'First day of the week', ['Monday', 'Saturday', 'Sunday']),
        ],
      },
    ],
  },
  {
    id: 'appearance',
    title: 'Appearance',
    icon: Palette,
    tint: 'bg-violet-600',
    groups: [
      {
        label: 'Colours',
        rows: [
          choice('appearance-theme', 'Theme', ['Same as the system', 'Light', 'Dark']),
          choice('appearance-accent', 'Accent colour', ['Blue', 'Green', 'Orange', 'Violet']),
          toggle('appearance-tint', 'Tint the windows with the accent colour', true),
        ],
      },
      {
        label: 'Text and motion',
        rows: [
          choice('appearance-text', 'Text size', ['Medium', 'Small', 'Large']),
          toggle('appearance-motion', 'Reduce motion'),
          toggle('appearance-transparency', 'Reduce transparency'),
        ],
      },
    ],
  },
  {
    id: 'notifications',
    title: 'Notifications',
    icon: Bell,
    tint: 'bg-red-600',
    groups: [
      {
        label: 'Alerts',
        rows: [
          toggle('notifications-allow', 'Allow notifications', true),
          toggle('notifications-sound', 'Play a sound', true),
          toggle('notifications-badge', 'Show the count on the icon', true),
          choice('notifications-style', 'Style', ['Banners', 'Alerts', 'None']),
        ],
      },
      {
        label: 'Quiet hours',
        rows: [
          toggle('notifications-quiet', 'Use quiet hours'),
          choice('notifications-from', 'From', ['22:00', '21:00', '23:00']),
          choice('notifications-to', 'To', ['07:00', '06:00', '08:00']),
        ],
      },
    ],
  },
  {
    id: 'sound',
    title: 'Sound',
    icon: Volume2,
    tint: 'bg-pink-600',
    groups: [
      {
        label: 'Output',
        rows: [
          choice('sound-output', 'Output device', ['Built-in speakers', 'Headphones', 'Display']),
          toggle('sound-effects', 'Play the sounds of the interface', true),
          toggle('sound-start', 'Play a sound at the start'),
        ],
      },
      {
        label: 'Input',
        rows: [
          choice('sound-input', 'Input device', ['Built-in microphone', 'Headset']),
          toggle('sound-noise', 'Reduce the noise of the room', true),
        ],
      },
    ],
  },
  {
    id: 'network',
    title: 'Network',
    icon: Wifi,
    tint: 'bg-sky-600',
    groups: [
      {
        label: 'Connection',
        rows: [
          info('network-status', 'Status', 'Connected'),
          info('network-address', 'Address', '192.168.4.27'),
          toggle('network-metered', 'Use less data on this network'),
        ],
      },
      {
        label: 'Proxy',
        rows: [
          choice('network-proxy', 'Proxy', ['Same as the system', 'None', 'Manual']),
          toggle('network-offline', 'Work offline'),
        ],
      },
    ],
  },
  {
    id: 'privacy',
    title: 'Privacy',
    icon: Lock,
    tint: 'bg-blue-700',
    groups: [
      {
        label: 'Data',
        rows: [
          toggle('privacy-usage', 'Send anonymous usage data'),
          toggle('privacy-crash', 'Send crash reports', true),
          choice('privacy-history', 'Keep the history for', ['30 days', '7 days', '1 year']),
        ],
      },
      {
        label: 'Lock',
        rows: [
          toggle('privacy-lock', 'Lock the app when the computer sleeps', true),
          choice('privacy-timeout', 'Lock after', ['5 minutes', '1 minute', '15 minutes']),
        ],
      },
    ],
  },
  {
    id: 'accounts',
    title: 'Accounts',
    icon: Users,
    tint: 'bg-emerald-700',
    groups: [
      {
        label: 'Signed in',
        rows: [
          info('accounts-name', 'Name', 'Mina Okafor'),
          info('accounts-email', 'Email', 'mina@portside.example'),
          info('accounts-plan', 'Plan', 'Team, 12 seats'),
        ],
      },
      {
        label: 'Sync',
        rows: [
          toggle('accounts-sync', 'Sync the settings between devices', true),
          choice('accounts-interval', 'Sync', ['Each 15 minutes', 'Each hour', 'By hand']),
        ],
      },
    ],
  },
  {
    id: 'storage',
    title: 'Storage',
    icon: HardDrive,
    tint: 'bg-amber-700',
    groups: [
      {
        label: 'On this computer',
        rows: [
          info('storage-documents', 'Documents', '2.4 GB'),
          info('storage-cache', 'Cache', '318 MB'),
          info('storage-free', 'Free', '112 GB'),
          toggle('storage-clean', 'Empty the cache each week', true),
        ],
      },
    ],
  },
  {
    id: 'keyboard',
    title: 'Keyboard',
    icon: Keyboard,
    tint: 'bg-zinc-600',
    groups: [
      {
        label: 'Typing',
        rows: [
          toggle('keyboard-spelling', 'Check the spelling while I type', true),
          toggle('keyboard-capitals', 'Start each sentence with a capital letter', true),
          choice('keyboard-layout', 'Shortcut set', ['Default', 'Compact', 'Custom']),
        ],
      },
    ],
  },
  {
    id: 'updates',
    title: 'Updates',
    icon: Download,
    tint: 'bg-teal-700',
    groups: [
      {
        label: 'Version',
        rows: [
          info('updates-version', 'Installed version', '2.4.1'),
          info('updates-checked', 'Last check', 'Today, 09:12'),
          toggle('updates-auto', 'Install updates automatically', true),
          choice('updates-channel', 'Channel', ['Stable', 'Beta']),
        ],
      },
    ],
  },
]
