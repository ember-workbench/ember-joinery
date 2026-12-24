import { Briefcase, FileText, Folder, Plane, Star, Trash2, User, Users, Utensils } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** One folder of the source list. A folder of the first level can have folders in it. */
export interface NoteFolder {
  id: string
  title: string
  icon: IconNode
  children?: NoteFolder[]
}

/** One section of the source list. */
export interface FolderGroup {
  id: string
  label: string
  folders: NoteFolder[]
}

export interface Note {
  id: string
  /** The id of its folder. */
  folder: string
  title: string
  excerpt: string
  date: string
  favourite?: boolean
}

export const GROUPS: FolderGroup[] = [
  {
    id: 'library',
    label: 'Library',
    folders: [
      { id: 'all', title: 'All notes', icon: FileText },
      { id: 'favourites', title: 'Favourites', icon: Star },
      { id: 'deleted', title: 'Recently deleted', icon: Trash2 },
    ],
  },
  {
    id: 'folders',
    label: 'Folders',
    folders: [
      {
        id: 'work',
        title: 'Work',
        icon: Briefcase,
        children: [
          { id: 'meetings', title: 'Meetings', icon: Users },
          { id: 'projects', title: 'Projects', icon: Folder },
        ],
      },
      {
        id: 'personal',
        title: 'Personal',
        icon: User,
        children: [
          { id: 'recipes', title: 'Recipes', icon: Utensils },
          { id: 'travel', title: 'Travel', icon: Plane },
        ],
      },
    ],
  },
]

/** Each folder by its id, with the ids of the folders whose notes it shows. */
export const FOLDERS: Record<string, NoteFolder & { shows: string[] }> = Object.fromEntries(
  GROUPS.flatMap(group => group.folders)
    .flatMap(folder => [folder, ...(folder.children ?? [])])
    .map(folder => [
      folder.id,
      { ...folder, shows: [folder.id, ...(folder.children ?? []).map(child => child.id)] },
    ]),
)

export const NOTES: Note[] = [
  {
    id: 'n1',
    folder: 'meetings',
    title: 'Weekly planning',
    excerpt:
      'Ship the export feature on Thursday. Mina owns the release notes. Check the migration.',
    date: 'Today, 09:40',
    favourite: true,
  },
  {
    id: 'n2',
    folder: 'projects',
    title: 'Search redesign',
    excerpt:
      'Results while the user types. Target: first results in less than 80 ms for 40,000 notes.',
    date: 'Today, 08:15',
  },
  {
    id: 'n3',
    folder: 'recipes',
    title: 'Lemon and herb chicken',
    excerpt:
      'Six thighs, two lemons, thyme, garlic. 200 degrees for 35 minutes, then rest for ten.',
    date: 'Yesterday',
    favourite: true,
  },
  {
    id: 'n4',
    folder: 'meetings',
    title: 'Design review',
    excerpt: 'The new sidebar: less contrast in the icons, more room between the two sections.',
    date: 'Yesterday',
  },
  {
    id: 'n5',
    folder: 'travel',
    title: 'Lisbon in October',
    excerpt:
      'Flights on the 3rd and the 10th. Book the tram museum and a table for Saturday night.',
    date: 'Monday',
  },
  {
    id: 'n6',
    folder: 'work',
    title: 'Hiring plan',
    excerpt:
      'Two engineers and one designer before the end of the quarter. Interviews start in May.',
    date: 'Monday',
  },
  {
    id: 'n7',
    folder: 'projects',
    title: 'Sync engine notes',
    excerpt:
      'Conflicts: keep the two versions and let the user pick. Never drop a change silently.',
    date: 'Sunday',
    favourite: true,
  },
  {
    id: 'n8',
    folder: 'personal',
    title: 'Books to read',
    excerpt:
      'The Overstory, A Month in the Country, The Dispossessed, and the new one from Olga T.',
    date: 'Saturday',
  },
  {
    id: 'n9',
    folder: 'meetings',
    title: 'Budget call',
    excerpt: 'Hosting is 12% over the plan. Move the image pipeline to the cheaper region in June.',
    date: 'Friday',
  },
  {
    id: 'n10',
    folder: 'recipes',
    title: 'Sourdough schedule',
    excerpt:
      'Feed at 08:00, mix at 13:00, four folds, shape at 18:00, and into the fridge overnight.',
    date: '12 May',
  },
  {
    id: 'n11',
    folder: 'travel',
    title: 'Packing list',
    excerpt: 'Passport, charger, rain jacket, the small camera, two books, and the blue notebook.',
    date: '10 May',
  },
  {
    id: 'n12',
    folder: 'projects',
    title: 'Export formats',
    excerpt:
      'Markdown and HTML first. PDF needs the print style sheet, so it comes one version later.',
    date: '8 May',
  },
  {
    id: 'n13',
    folder: 'personal',
    title: 'Garden plan',
    excerpt:
      'Tomatoes on the south wall, beans behind them, and herbs in the three pots by the door.',
    date: '2 May',
  },
  {
    id: 'n14',
    folder: 'work',
    title: 'Ideas for the offsite',
    excerpt: 'A morning of short talks, a long lunch, then two hours to fix the bugs nobody owns.',
    date: '28 April',
  },
  {
    id: 'n15',
    folder: 'deleted',
    title: 'Old roadmap',
    excerpt: 'The plan from last year. The new plan replaces each item in this list.',
    date: '20 April',
  },
  {
    id: 'n16',
    folder: 'deleted',
    title: 'Scratch',
    excerpt: 'Numbers from a call: 214, 80, 40,000. No longer needed.',
    date: '18 April',
  },
]
