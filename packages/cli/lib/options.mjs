// The options of `ember-joinery add`: shadcn's flags, and the usage that names them.
export const DEFAULT_PATH = 'app/joinery'
export const SHOWN = 5 // --diff and --view without a path show this many files, as shadcn's do

export const USAGE = `Usage: ember-joinery add [components...] [options]
       ember-joinery list
       ember-joinery --version

Options for add:
  -y, --yes            skip the confirmation prompt (changed files are kept)
  -o, --overwrite      overwrite existing files
  -c, --cwd <cwd>      the app's folder (default: the current folder)
  -a, --all            add every component
  -p, --path <path>    where the files go (default: joinery.json's path, or ${DEFAULT_PATH})
  -s, --silent         mute output
      --dry-run        show what would change, and write nothing
      --diff [path]    show diffs: the first ${SHOWN} changed files, or that file (implies --dry-run)
      --view [path]    show this version's files: the first ${SHOWN}, or that one (implies --dry-run)
`

const FLAGS = {
  '-y': 'yes',
  '--yes': 'yes',
  '-o': 'overwrite',
  '--overwrite': 'overwrite',
  '-a': 'all',
  '--all': 'all',
  '-s': 'silent',
  '--silent': 'silent',
  '--dry-run': 'dryRun',
  '-h': 'help',
  '--help': 'help',
}
const VALUES = { '-c': 'cwd', '--cwd': 'cwd', '-p': 'path', '--path': 'path' }

/**
 * The value of `--diff` or `--view`: the next argument, when it is a file name (it has a dot,
 * which no component name does), or `true`.
 */
const optionalPath = next =>
  next !== undefined && next.includes('.') && !next.startsWith('-') ? next : true

/** Reads the option at `i` into `options`, and gives the index of its last argument. */
function readOption(argv, i, options) {
  const arg = argv[i]
  if (Object.hasOwn(FLAGS, arg)) {
    options[FLAGS[arg]] = true
    return i
  }
  if (Object.hasOwn(VALUES, arg)) {
    if (argv[i + 1] === undefined) throw new Error(`${arg} needs a value`)
    options[VALUES[arg]] = argv[i + 1]
    return i + 1
  }
  if (arg !== '--diff' && arg !== '--view') throw new Error(`Unknown option ${arg}`)
  const path = optionalPath(argv[i + 1])
  options[arg.slice(2)] = path
  return path === true ? i : i + 1
}

/** shadcn's flags. `--diff` and `--view` take an optional path. */
export function parse(argv) {
  const options = { names: [] }
  for (let i = 0; i < argv.length; i++) {
    if (argv[i].startsWith('-')) i = readOption(argv, i, options)
    else options.names.push(argv[i])
  }
  return options
}
