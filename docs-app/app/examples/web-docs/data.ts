export const GROUPS = ['Get started', 'Guides', 'Reference'] as const

export const VERSIONS = ['v3.2', 'v3.1', 'v2.9']

export interface DocSection {
  /** The id of the heading, which the table of contents links to. */
  id: string
  heading: string
  body: string[]
}

export interface DocPage {
  id: string
  group: (typeof GROUPS)[number]
  title: string
  lead: string
  sections: DocSection[]
}

const slug = (text: string) => text.toLowerCase().replace(/[^a-z0-9]+/g, '-')

/** One page. Each section is its heading, then its paragraphs. */
function page(
  group: DocPage['group'],
  title: string,
  lead: string,
  sections: [heading: string, ...body: string[]][],
): DocPage {
  const id = slug(title)
  return {
    id,
    group,
    title,
    lead,
    sections: sections.map(([heading, ...body]) => ({
      id: `docs-${id}-${slug(heading)}`,
      heading,
      body,
    })),
  }
}

/** The pages, in reading order. Previous and Next follow this order. */
export const PAGES: DocPage[] = [
  page('Get started', 'Introduction', 'Fernbank keeps the plan of a release in one place.', [
    [
      'What Fernbank is',
      'Fernbank is a workspace for release plans. A plan has notes, tasks and dates, and each team reads the same copy.',
      'You write a plan as plain text. Fernbank finds the tasks in the text and follows them until the release ships.',
    ],
    [
      'Who it is for',
      'Product teams use it to write the plan. Engineering teams use it to see what changed since yesterday.',
      'Support and sales teams read the same plan, so they know what a customer gets and when.',
    ],
    [
      'How a plan moves',
      'A plan starts as a draft. When the owner publishes it, each task gets an owner and a date.',
      'A task moves from the backlog to review, and then to done. The plan shows the percentage that is done.',
      'When the last task is done, Fernbank writes the changelog from the plan.',
    ],
    [
      'Where to go next',
      'Install the command line tool, then follow the quick start. It takes about ten minutes.',
      'If you move from another tool, read the guide on how to import data first.',
    ],
  ]),
  page('Get started', 'Installation', 'Install the command line tool and sign in.', [
    [
      'Requirements',
      'You need Node 22 or later. The tool runs on macOS, Linux and Windows.',
      'You also need a Fernbank account. The Starter plan is free for three people.',
    ],
    [
      'Install the tool',
      'Install the package for all projects on your computer. The command name is fernbank.',
      'To install it for one project only, add it to the development dependencies of that project.',
    ],
    [
      'Sign in',
      'Run the sign-in command. It opens a browser window, and you approve the computer there.',
      'The tool keeps a token in the keychain of your system. It does not write the token to a file.',
    ],
    [
      'Check the installation',
      'Run the status command. It shows your name, your workspace and the version of the tool.',
      'If the command shows an error, see the list of error codes in the command line reference.',
    ],
  ]),
  page('Get started', 'Quick start', 'Write a plan and publish it in ten minutes.', [
    [
      'Make a plan',
      'Run the new command with a name. Fernbank makes a file with a title, a date and an empty list of tasks.',
      'Open the file in your editor. Each line that starts with a square bracket is a task.',
    ],
    [
      'Add tasks',
      'Write one task on each line. Put the owner after an at sign and the date after a number sign.',
      'A task without an owner goes to the backlog. A task without a date has no deadline.',
    ],
    [
      'Publish',
      'Run the publish command. Fernbank shows the changes and asks you to confirm them.',
      'After you confirm, each owner gets a message with their tasks.',
    ],
    [
      'Follow the release',
      'The board shows each task in its column. The plan page shows the percentage that is done.',
      'Run the status command at any time to see the same numbers in your terminal.',
    ],
  ]),
  page('Guides', 'Theming', 'Give the plan pages the colours and the type of your brand.', [
    [
      'Tokens',
      'A theme is a set of tokens: colours, a radius and two font families. Each page reads the tokens.',
      'Change a token in the workspace settings, and each page changes with it.',
    ],
    [
      'Dark mode',
      'Each colour token has a light value and a dark value. Fernbank follows the setting of the reader.',
      'To test the dark values, use the switch at the top of the theme editor.',
    ],
    [
      'Custom fonts',
      'Upload a font file in the WOFF2 format. Fernbank serves it from the same address as your pages.',
      'Use one family for headings and one for text. More families make the pages slow.',
    ],
    [
      'Share a theme',
      'Export the theme as a file. A second workspace can import that file.',
      'The file has the tokens only. It does not have the fonts.',
    ],
  ]),
  page('Guides', 'Importing data', 'Move plans from a spreadsheet or from another tool.', [
    [
      'From a spreadsheet',
      'Save the sheet as a CSV file. The first row must have the names of the columns.',
      'Run the import command with the file. Fernbank shows how it reads each column before it writes.',
    ],
    [
      'Map the columns',
      'Fernbank needs a title for each task. The owner, the date and the status are optional.',
      'If a column has a different name, give the mapping as an option of the command.',
    ],
    [
      'From another tool',
      'Fernbank reads the export files of the most common planning tools.',
      'Comments and attachments come with the tasks. The history of a task does not.',
    ],
    [
      'After the import',
      'The import makes a draft plan. Read it, correct it, and then publish it.',
      'You can run the import again. Fernbank updates the tasks that it finds and adds the new ones.',
    ],
  ]),
  page('Guides', 'Permissions', 'Control who can read, write and publish a plan.', [
    [
      'Roles',
      'A workspace has four roles: owner, admin, member and guest.',
      'A guest reads the plans that a member shares. A guest does not use a seat.',
    ],
    [
      'Plan access',
      'Each plan is open to the workspace, or closed to a list of people.',
      'Only the owner of a plan and the admins can change its access.',
    ],
    [
      'Publish rights',
      'By default, each member can publish. To change this, set the publish role in the settings.',
      'A member without the right can ask for a review. An admin then publishes the plan.',
    ],
  ]),
  page('Reference', 'Configuration', 'Each key of the fernbank.config file.', [
    [
      'The file',
      'Fernbank reads fernbank.config.json from the root of the project. Each key is optional.',
      'A key in the file wins over the setting of the workspace.',
    ],
    [
      'Workspace keys',
      'The workspace key is the address of your workspace. The token key is the name of an environment variable.',
      'Do not write a token in the file. Fernbank refuses a file that has one.',
    ],
    [
      'Plan keys',
      'The plans key is a folder. Fernbank reads each text file in it as a plan.',
      'The dateFormat key sets how the tool reads a date. The default is the ISO format.',
    ],
    [
      'Output keys',
      'The changelog key is the path of the file that Fernbank writes at the end of a release.',
      'The quiet key stops all messages except errors.',
    ],
  ]),
  page('Reference', 'Command line', 'Each command of the fernbank tool.', [
    [
      'Global options',
      'Each command takes the config option, which is the path of a config file.',
      'The json option prints the result as JSON, for a script to read.',
    ],
    [
      'Plan commands',
      'The new command makes a plan. The publish command sends it to the workspace.',
      'The status command shows the tasks that are open, and the percentage that is done.',
    ],
    [
      'Data commands',
      'The import command reads a CSV file or an export file. The export command writes one.',
      'Each data command has a dry-run option. It shows the changes and writes nothing.',
    ],
    [
      'Error codes',
      'The tool exits with 0 when the command is successful, and with 1 when it is not.',
      'An exit code of 2 means that the token is not valid. Sign in again.',
    ],
  ]),
  page('Reference', 'Changelog', 'What changed in each version.', [
    [
      'Version 3.2',
      'The import command reads export files from two more tools.',
      'The board has a zoom control. The status command is two times faster.',
    ],
    [
      'Version 3.1',
      'Themes have a dark value for each colour token.',
      'Guests can add comments to a plan that a member shares.',
    ],
    [
      'Version 2.9',
      'This is the last version that runs on Node 20.',
      'The publish command shows the changes before it writes them.',
    ],
  ]),
]

export const pagesIn = (group: string): DocPage[] => PAGES.filter(page => page.group === group)
