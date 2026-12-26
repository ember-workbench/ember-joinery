// `ember-joinery add` and `ember-joinery list`: copy Joinery's components into an app, as
// shadcn's `add` does, with its flags. Updating is `add` again: --dry-run, --diff and --view
// look before anything is written, and --overwrite takes this version's files.
import { spawnSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { createInterface } from 'node:readline/promises'
import { basename, dirname, isAbsolute, join, posix, relative, resolve, sep } from 'node:path'
import { fileURLToPath } from 'node:url'
import { normalize, unifiedDiff } from './diff.mjs'
import { DEFAULT_PATH, SHOWN, USAGE, parse } from './options.mjs'

export { unifiedDiff }

const REGISTRY = join(dirname(fileURLToPath(import.meta.url)), '../registry')
const CONFIG = 'joinery.json'
/** Levenshtein distance, for "did you mean". */
function distance(a, b) {
  const row = Array.from({ length: b.length + 1 }, (_, i) => i)
  for (let i = 1; i <= a.length; i++) {
    let previous = row[0]
    row[0] = i
    for (let j = 1; j <= b.length; j++) {
      const current = row[j]
      row[j] = Math.min(row[j] + 1, row[j - 1] + 1, previous + (a[i - 1] === b[j - 1] ? 0 : 1))
      previous = current
    }
  }
  return row[b.length]
}

/** `^1.2.3`, `~1.2.3` or `1.2.3` → [1, 2, 3]; anything else (workspace:, file:, a tag) → null. */
const baseVersion = range =>
  range
    .match(/^[\^~]?(\d+)\.(\d+)\.(\d+)$/)
    ?.slice(1)
    .map(Number)

const older = (a, b) => {
  for (let i = 0; i < 3; i++) if (a[i] !== b[i]) return a[i] < b[i]
  return false
}

/** The package manager the lockfile names, as shadcn picks it. */
function packageManager(cwd) {
  if (existsSync(join(cwd, 'pnpm-lock.yaml'))) return 'pnpm'
  if (existsSync(join(cwd, 'yarn.lock'))) return 'yarn'
  if (existsSync(join(cwd, 'bun.lock')) || existsSync(join(cwd, 'bun.lockb'))) return 'bun'
  return 'npm'
}

/**
 * How to run the install. Windows needs a shell to run `pnpm.cmd` and the like, and cmd.exe
 * treats a bare `^` as an escape, so `lucide@^0.474.0` would install exactly 0.474.0: quoted,
 * it stays a range.
 */
export function installCommand(pm, specs, platform = process.platform) {
  const windows = platform === 'win32'
  return {
    command: pm,
    args: [pm === 'npm' ? 'install' : 'add', ...(windows ? specs.map(spec => `"${spec}"`) : specs)],
    shell: windows,
  }
}

/** The packages as a shell takes them: a range such as `>=0.3.0 <0.10.0` needs quotes. */
const shellSpecs = specs => specs.map(spec => (/[\s<>]/.test(spec) ? `"${spec}"` : spec)).join(' ')

function defaultInstall(pm, specs, cwd) {
  const { command, args, shell } = installCommand(pm, specs)
  const result = spawnSync(command, args, { cwd, stdio: 'inherit', shell })
  if (result.status !== 0) throw new Error(`${pm} could not install ${shellSpecs(specs)}`)
}

async function defaultConfirm(question) {
  const rl = createInterface({ input: process.stdin, output: process.stdout })
  try {
    return /^y(es)?$/i.test((await rl.question(`${question} (y/N) `)).trim())
  } finally {
    rl.close()
  }
}

/** What joinery.json records of a copy: the hash of the text the CLI wrote. */
const hash = text => createHash('sha256').update(normalize(text)).digest('hex')

/** The components asked for and every component they import, in a stable order. */
function withDependencies(names, manifest) {
  const wanted = new Set()
  const visit = name => {
    if (wanted.has(name)) return
    wanted.add(name)
    manifest.items[name].registryDependencies.forEach(visit)
  }
  names.forEach(visit)
  return [...wanted]
}

/** Says that a component does not exist, with the names that are near. */
function reportUnknown(name, names, stderr) {
  const near = names.filter(n => distance(n, name) <= 2 || n.includes(name)).slice(0, 5)
  stderr(`Unknown component "${name}".${near.length ? ` Did you mean: ${near.join(', ')}?` : ''}\n`)
  stderr('Run `ember-joinery list` to see them all.\n')
}

/** The names of the components to add, or `undefined` after it says what is wrong with them. */
function requestedNames(options, manifest, stderr) {
  if (!options.all && options.names.length === 0) {
    stderr(`Name a component to add, or pass --all.\n\n${USAGE}`)
    return undefined
  }
  const names = Object.keys(manifest.items)
  const unknown = options.names.find(name => !Object.hasOwn(manifest.items, name))
  if (unknown !== undefined) {
    reportUnknown(unknown, names, stderr)
    return undefined
  }
  return options.all ? names : options.names
}

/** The JSON of a file, or `fallback` when there is no such file. */
const readJson = (file, fallback) =>
  existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : fallback

const isOutside = (cwd, path) =>
  isAbsolute(path) || relative(cwd, resolve(cwd, path)).split(sep)[0] === '..'

/** True when `--path` names a folder that is not the one of joinery.json. */
const isMoved = (given, config) =>
  config?.path != null && given && posix.normalize(given) !== posix.normalize(config.path)

/** The folder of the copies, or `undefined` after it says what is wrong with it. */
function copiesPath(cwd, given, config, stderr) {
  if (isMoved(given, config)) {
    stderr(
      `joinery.json keeps the copies in ${config.path}. To move them, move the files and edit its "path".\n`,
    )
    return undefined
  }
  const path = given ?? config?.path ?? DEFAULT_PATH
  if (isOutside(cwd, path)) {
    stderr(`The copies' path must be inside the app, relative to it: "${path}" isn't.\n`)
    return undefined
  }
  return path
}

/** `update`: the copy is what an earlier add wrote, untouched. `overwrite`: it was edited. */
function statusOf(yours, theirs, recorded) {
  if (yours === null) return 'create'
  if (normalize(yours) === normalize(theirs)) return 'unchanged'
  return recorded === hash(yours) ? 'update' : 'overwrite'
}

/** Each file of the components: this version's text, the app's text, and what add would do. */
function plannedFiles(items, { manifest, registryDir, cwd, path, recorded }) {
  return [...new Set(items.flatMap(name => manifest.items[name].files))].map(file => {
    const target = join(cwd, path, file)
    const theirs = readFileSync(join(registryDir, 'files', file), 'utf8')
    const yours = existsSync(target) ? readFileSync(target, 'utf8') : null
    const status = statusOf(yours, theirs, recorded[file])
    return { file, shown: posix.join(path, file), target, theirs, yours, status }
  })
}

/** True when the app's range of one of Joinery's packages is older than this version's. */
function isOutdated(name, have, range) {
  const ours = baseVersion(range)
  const theirs = baseVersion(have)
  return name.startsWith('@ember-joinery/') && ours && theirs && older(theirs, ours)
}

/** The npm packages to install: the missing ones, and @ember-joinery/* when the app's is older. */
function packagesToInstall(items, manifest, declared) {
  const needed = new Set(items.flatMap(name => manifest.items[name].dependencies))
  return [...needed].sort().flatMap(name => {
    const range = manifest.dependencies[name]
    const have = declared[name]
    return have === undefined || isOutdated(name, have, range) ? [`${name}@${range}`] : []
  })
}

/** A path picks one file, by its path or its name, as shadcn's `--diff button.tsx` does. */
function picked(files, arg) {
  if (arg === true) return files
  const want = arg.replace(/\\/g, '/').replace(/^\.\//, '')
  return files.filter(f => f.file === want || f.shown === want || basename(f.file) === want)
}

/** The path of `--diff` or `--view` that names no file of the plan, if there is one. */
const unmatchedPath = (options, files) =>
  [options.diff, options.view].find(arg => arg && arg !== true && picked(files, arg).length === 0)

function showView({ options, files, log }) {
  const chosen = picked(files, options.view)
  for (const f of chosen.slice(0, SHOWN)) log(`// ${f.shown}\n${f.theirs}\n`)
  if (options.view === true && chosen.length > SHOWN)
    log(`… and ${chosen.length - SHOWN} more files.\n`)
}

function showDiff({ options, files, manifest, log }) {
  const chosen = picked(files, options.diff).filter(f => f.status !== 'unchanged')
  const isCut = options.diff === true && chosen.length > SHOWN
  for (const f of isCut ? chosen.slice(0, SHOWN) : chosen)
    log(unifiedDiff(f.shown, f.yours ?? '', f.theirs, manifest.version))
  if (isCut) log(`… and ${chosen.length - SHOWN} more changed files. Name one: --diff <file>.\n`)
  if (chosen.length === 0) log('No changes.\n')
}

function showPlan({ files, items, specs, config, manifest, log }) {
  log(`ember-joinery ${manifest.version}: add ${items.join(', ')}\n\n`)
  for (const f of files) log(`  ${f.status.padEnd(9)}  ${f.shown}\n`)
  if (!config) log(`  ${'create'.padEnd(9)}  ${CONFIG}\n`)
  log(specs.length ? `\nWould install: ${shellSpecs(specs)}\n` : '\nNo npm packages to install.\n')
}

/** Shows what add would do, for the flags that write nothing. True when one of them is set. */
function preview(plan) {
  const { options } = plan
  if (options.view) showView(plan)
  else if (options.diff) showDiff(plan)
  else if (options.dryRun) showPlan(plan)
  else return false
  return true
}

/** True when the user takes this version of a file that was edited. */
async function mayOverwrite(f, options, { isTTY, confirm }) {
  if (options.overwrite) return true
  if (!isTTY || options.yes) return false
  return confirm(`${f.shown} already exists and differs. Overwrite it?`)
}

/** Writes the files that changed, and gives the ones written and the ones kept. */
async function writeFiles({ files, options }, io) {
  const written = []
  const skipped = []
  for (const f of files) {
    if (f.status === 'unchanged') continue
    if (f.status === 'overwrite' && !(await mayOverwrite(f, options, io))) {
      skipped.push(f)
      continue
    }
    mkdirSync(dirname(f.target), { recursive: true })
    writeFileSync(f.target, f.theirs)
    written.push(f)
  }
  return { written, skipped }
}

/** Writes joinery.json. A skipped file keeps its old record, so it still counts as edited. */
function writeRecord({ files, path, recorded, configFile }, written) {
  const record = { ...recorded }
  for (const f of files)
    if (f.status === 'unchanged' || written.includes(f)) record[f.file] = hash(f.theirs)
  const sorted = Object.fromEntries(Object.entries(record).sort(([a], [b]) => a.localeCompare(b)))
  writeFileSync(configFile, `${JSON.stringify({ path, files: sorted }, null, 2)}\n`)
}

/** Says which edited files the app keeps. */
function reportSkipped(skipped, log) {
  const s = skipped.length === 1 ? '' : 's'
  log(`\nSkipped ${skipped.length} changed file${s} (yours are kept):\n`)
  for (const f of skipped) log(`  ${f.shown}\n`)
  log('Compare with --diff <file>, then take this version with --overwrite.\n')
}

function reportFiles(written, skipped, log) {
  for (const f of written) log(`${f.status === 'create' ? 'Created' : 'Updated'} ${f.shown}\n`)
  if (skipped.length) reportSkipped(skipped, log)
  else if (written.length === 0) log('Everything is up to date.\n')
}

/** Says what the app still needs before it can build and style the copies. */
function reportMissing(declared, log) {
  if (!declared['@ember-joinery/ember']) {
    log(
      "\nJoinery's CSS styles the copies: install @ember-joinery/ember and import its CSS " +
        '(https://ember-workbench.dev/joinery/guide/getting-started/installation.md).\n',
    )
  }
  if (!declared.typescript) {
    log(
      '\nThe copies are TypeScript (.gts). Your app needs TypeScript and ' +
        '@babel/plugin-transform-typescript in its Babel config to build them.\n',
    )
  }
}

/** What the app has: its joinery.json, with the files it records, and its npm packages. */
function readApp(cwd) {
  const configFile = join(cwd, CONFIG)
  const config = readJson(configFile, null)
  return { cwd, configFile, config, recorded: config?.files ?? {} }
}

/** The npm packages that the app declares, with their ranges. */
function declaredPackages(cwd) {
  const app = readJson(join(cwd, 'package.json'), {})
  return { ...app.devDependencies, ...app.dependencies }
}

/** Everything `add` needs to show or to write, or `undefined` after it says what is wrong. */
function planAdd(options, manifest, { cwd: folder, registryDir, stdout, stderr }) {
  const cwd = resolve(folder ?? process.cwd(), options.cwd ?? '.')
  const names = requestedNames(options, manifest, stderr)
  if (!names) return undefined
  const items = withDependencies(names, manifest)

  const app = readApp(cwd)
  const path = copiesPath(cwd, options.path, app.config, stderr)
  if (path === undefined) return undefined
  const files = plannedFiles(items, { ...app, manifest, registryDir, path })

  const declared = declaredPackages(cwd)
  const specs = packagesToInstall(items, manifest, declared)
  const unmatched = unmatchedPath(options, files)
  if (unmatched) {
    const shown = files.map(f => `  ${f.shown}\n`).join('')
    stderr(`${unmatched} isn't one of the files this adds:\n${shown}`)
    return undefined
  }
  const log = options.silent ? () => {} : stdout
  return { ...app, options, manifest, items, path, files, declared, specs, log }
}

/** `ember-joinery add`. Resolves to the exit code. */
async function add(options, manifest, io) {
  const plan = planAdd(options, manifest, io)
  if (!plan) return 1
  if (preview(plan)) return 0

  const { cwd, declared, specs, log } = plan
  const { install } = io
  const { written, skipped } = await writeFiles(plan, io)
  writeRecord(plan, written)
  reportFiles(written, skipped, log)
  if (specs.length) {
    const pm = packageManager(cwd)
    log(`\nInstalling ${shellSpecs(specs)} with ${pm}…\n`)
    install(pm, specs, cwd)
  }
  reportMissing(declared, log)
  return 0
}

/** The text of `--help` or `--version` in the place of the command, else `undefined`. */
function flagText(command, manifest) {
  if (['--help', '-h', 'help'].includes(command)) return USAGE
  if (['--version', '-v'].includes(command)) return `${manifest.version}\n`
  return undefined
}

/** Runs a command with its options. Resolves to the exit code. */
async function runCommand(command, options, manifest, terminal) {
  const { stdout, stderr } = terminal
  if (command === 'list') {
    stdout(`${Object.keys(manifest.items).join('\n')}\n`)
    return 0
  }
  if (command === 'add') return add(options, manifest, terminal)
  stderr(`Unknown command "${command}".\n\n${USAGE}`)
  return 1
}

/** The terminal, the prompt and the installer of the process, for what `io` does not give. */
const withDefaults = ({
  cwd,
  registryDir = REGISTRY,
  isTTY = Boolean(process.stdin.isTTY && process.stdout.isTTY),
  stdout = text => process.stdout.write(text),
  stderr = text => process.stderr.write(text),
  confirm = defaultConfirm,
  install = defaultInstall,
}) => ({ cwd, registryDir, isTTY, stdout, stderr, confirm, install })

/**
 * Runs the CLI. Everything it touches outside the app's folder comes in through `io`, so the
 * tests can drive it: where the registry is, the terminal, the prompt and the installer.
 * Resolves to the exit code.
 */
export async function run(argv, io = {}) {
  const terminal = withDefaults(io)
  const { stdout, stderr } = terminal
  const [command, ...rest] = argv
  const manifest = JSON.parse(readFileSync(join(terminal.registryDir, 'manifest.json'), 'utf8'))
  const text = flagText(command, manifest)
  if (text !== undefined) {
    stdout(text)
    return 0
  }

  let options
  try {
    options = parse(rest)
  } catch (error) {
    stderr(`${error.message}\n\n${USAGE}`)
    return 1
  }
  if (!command || options.help) {
    stdout(USAGE)
    return command ? 0 : 1
  }
  return runCommand(command, options, manifest, terminal)
}
