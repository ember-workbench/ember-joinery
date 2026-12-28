import { test } from 'node:test'
import { createHash } from 'node:crypto'
import assert from 'node:assert/strict'
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { buildRegistry } from '../packages/cli/lib/build-registry.mjs'
import { installCommand, run, unifiedDiff } from '../packages/cli/lib/cli.mjs'

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const registryDir = mkdtempSync(join(tmpdir(), 'cli-registry-'))
buildRegistry({ emberDir: join(root, 'packages/ember'), outDir: registryDir, version: '1.2.0' })
const { dependencies: ranges } = JSON.parse(
  readFileSync(join(registryDir, 'manifest.json'), 'utf8'),
)
/** What @ember-joinery/primitives takes from the app, at the ranges of the manifest. */
const PEERS = ['@real-enums/core', '@switchyard-ts/core', '@switchyard-ts/ember']
const peers = Object.fromEntries(PEERS.map(name => [name, ranges[name]]))
const peerSpecs = PEERS.map(name => `${name}@${ranges[name]}`)
const source = file => readFileSync(join(registryDir, 'files', file), 'utf8')

/** A throwaway app: a package.json with these dependencies, and a pnpm lockfile. */
function app(dependencies = {}) {
  const cwd = mkdtempSync(join(tmpdir(), 'cli-app-'))
  writeFileSync(join(cwd, 'package.json'), JSON.stringify({ name: 'my-app', dependencies }))
  writeFileSync(join(cwd, 'pnpm-lock.yaml'), '')
  return cwd
}

/** Runs the CLI in `cwd`, collecting what it prints and what it installs. */
async function cli(cwd, args, { isTTY = false, answer = false } = {}) {
  const out = []
  const installs = []
  const questions = []
  const code = await run(args, {
    cwd,
    registryDir,
    isTTY,
    stdout: text => out.push(text),
    stderr: text => out.push(text),
    confirm: async question => (questions.push(question), answer),
    install: (pm, specs, dir) => installs.push({ pm, specs, dir }),
  })
  return { code, output: out.join(''), installs, questions }
}

const target = (cwd, file) => join(cwd, 'app/joinery', file)

test('add copies the component, the components it imports and its -private files', async () => {
  const cwd = app()
  const { code } = await cli(cwd, ['add', 'dialog'])
  assert.equal(code, 0)
  for (const file of ['components/dialog.gts', 'components/button.gts', 'components/icon.gts']) {
    assert.equal(readFileSync(target(cwd, file), 'utf8'), source(file), file)
  }
})

test('add installs the npm packages the copies need with the lockfile’s package manager', async () => {
  const cwd = app()
  const { installs } = await cli(cwd, ['add', 'dialog'])
  assert.deepEqual(installs, [
    {
      pm: 'pnpm',
      specs: [
        '@ember-joinery/primitives@^1.2.0',
        peerSpecs[0],
        '@sindresorhus/is@^8.1.0',
        ...peerSpecs.slice(1),
        'lucide@^0.474.0',
      ],
      dir: cwd,
    },
  ])
})

test('add installs nothing the app already has, and leaves workspace and file specs alone', async () => {
  const cwd = app({
    '@ember-joinery/primitives': 'workspace:*',
    '@sindresorhus/is': '^8.1.0',
    lucide: '^0.400.0',
    ...peers,
  })
  const { installs } = await cli(cwd, ['add', 'dialog'])
  assert.deepEqual(installs, [])
})

test('an app that has primitives but not Switchyard gets Switchyard', async () => {
  const cwd = app({
    '@ember-joinery/primitives': '^1.2.0',
    '@sindresorhus/is': '^8.1.0',
    lucide: '^0.474.0',
  })
  const { installs } = await cli(cwd, ['add', 'dialog'])
  assert.deepEqual(installs[0].specs, peerSpecs)
})

test('the output puts quotes around a range that a shell would split', async () => {
  const quoted = `"@switchyard-ts/ember@${ranges['@switchyard-ts/ember']}"`
  for (const args of [
    ['add', 'dialog', '--dry-run'],
    ['add', 'dialog'],
  ]) {
    const { output } = await cli(app(), args)
    assert.ok(output.includes(quoted), output)
  }
})

test('an update bumps @ember-joinery/primitives when the app’s range is older', async () => {
  const older = app({ '@ember-joinery/primitives': '^1.0.0', lucide: '^0.474.0', ...peers })
  assert.deepEqual((await cli(older, ['add', 'button'])).installs[0].specs, [
    '@ember-joinery/primitives@^1.2.0',
  ])
  const newer = app({ '@ember-joinery/primitives': '^1.3.0', lucide: '^0.474.0', ...peers })
  assert.deepEqual((await cli(newer, ['add', 'button'])).installs, [])
})

test('the first add writes joinery.json, and later runs read its path', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button', '--path', 'app/ui'])
  assert.deepEqual(JSON.parse(readFileSync(join(cwd, 'joinery.json'), 'utf8')).path, 'app/ui')
  assert.ok(existsSync(join(cwd, 'app/ui/components/button.gts')))
  await cli(cwd, ['add', 'badge'])
  assert.ok(existsSync(join(cwd, 'app/ui/components/badge.gts')))
})

test('a file identical to this version’s is left alone, and not reported', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button'])
  const { output, questions } = await cli(cwd, ['add', 'button'], { isTTY: true })
  assert.deepEqual(questions, [])
  assert.doesNotMatch(output, /skipped/i)
})

test('a changed file prompts in a terminal, and is overwritten on yes', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button'])
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  const { questions } = await cli(cwd, ['add', 'button'], { isTTY: true, answer: true })
  assert.equal(questions.length, 1)
  assert.match(questions[0], /button\.gts already exists/)
  assert.equal(
    readFileSync(target(cwd, 'components/button.gts'), 'utf8'),
    source('components/button.gts'),
  )
})

test('a changed file is kept on no, under --yes, and without a terminal, and the skip is reported', async () => {
  for (const [args, options] of [
    [['add', 'button'], { isTTY: true, answer: false }],
    [['add', 'button', '--yes'], { isTTY: true }],
    [['add', 'button', '-y'], { isTTY: true }],
    [['add', 'button'], { isTTY: false }],
  ]) {
    const cwd = app()
    await cli(cwd, ['add', 'button'])
    writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
    const { output, questions } = await cli(cwd, args, options)
    assert.equal(
      readFileSync(target(cwd, 'components/button.gts'), 'utf8'),
      'mine\n',
      args.join(' '),
    )
    assert.match(output, /Skipped.*button\.gts/s, args.join(' '))
    if (!options.answer && args.length > 2) assert.deepEqual(questions, [])
  }
})

test('--overwrite (-o) replaces changed files without asking', async () => {
  for (const flag of ['--overwrite', '-o']) {
    const cwd = app()
    await cli(cwd, ['add', 'button'])
    writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
    const { questions } = await cli(cwd, ['add', 'button', flag], { isTTY: true })
    assert.deepEqual(questions, [])
    assert.equal(
      readFileSync(target(cwd, 'components/button.gts'), 'utf8'),
      source('components/button.gts'),
    )
  }
})

test('--dry-run lists what would happen and writes nothing', async () => {
  const cwd = app()
  const { output, installs } = await cli(cwd, ['add', 'dialog', '--dry-run'])
  assert.match(output, /create.*components\/dialog\.gts/)
  assert.match(output, /@ember-joinery\/primitives@\^1\.2\.0/)
  assert.deepEqual(installs, [])
  assert.ok(!existsSync(join(cwd, 'app')))
  assert.ok(!existsSync(join(cwd, 'joinery.json')))
})

test('--dry-run marks each file create, overwrite or unchanged', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'dialog'])
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  const { output } = await cli(cwd, ['add', 'dialog', '--dry-run'])
  assert.match(output, /overwrite.*components\/button\.gts/)
  assert.match(output, /unchanged.*components\/dialog\.gts/)
})

test('--diff shows each changed file against this version, and writes nothing', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'dialog'])
  const mine = `${source('components/button.gts')}// mine\n`
  writeFileSync(target(cwd, 'components/button.gts'), mine)
  const { output } = await cli(cwd, ['add', 'dialog', '--diff'])
  assert.match(output, /--- .*components\/button\.gts/)
  assert.doesNotMatch(output, /--- .*components\/dialog\.gts/)
  assert.equal(readFileSync(target(cwd, 'components/button.gts'), 'utf8'), mine)
})

test('--diff <path> shows only that file', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'dialog'])
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  writeFileSync(target(cwd, 'components/icon.gts'), 'mine\n')
  const { output } = await cli(cwd, ['add', 'dialog', '--diff', 'icon.gts'])
  assert.match(output, /components\/icon\.gts/)
  assert.doesNotMatch(output, /components\/button\.gts/)
})

test('--diff without a path shows at most the first 5 files', async () => {
  const cwd = app()
  const { output } = await cli(cwd, ['add', '--all', '--diff'])
  assert.equal(output.match(/^--- /gm).length, 5)
  assert.match(output, /more/)
})

test('--view prints this version’s files, or the one named, and writes nothing', async () => {
  const cwd = app()
  const { output } = await cli(cwd, ['add', 'dialog', '--view', 'dialog.gts'])
  assert.ok(output.includes(source('components/dialog.gts')))
  assert.ok(!output.includes(source('components/button.gts')))
  assert.ok(!existsSync(join(cwd, 'app')))
})

test('--all (-a) adds every component', async () => {
  const cwd = app()
  await cli(cwd, ['add', '-a'])
  assert.ok(existsSync(target(cwd, 'components/sidebar.gts')))
  assert.ok(existsSync(target(cwd, 'components/accordion.gts')))
})

test('--cwd (-c) runs in another folder', async () => {
  const cwd = app()
  await cli(tmpdir(), ['add', 'badge', '-c', cwd])
  assert.ok(existsSync(target(cwd, 'components/badge.gts')))
})

test('--silent (-s) prints nothing', async () => {
  const { output } = await cli(app(), ['add', 'badge', '-s'])
  assert.equal(output, '')
})

test('an unknown component is an error that suggests the near names', async () => {
  const cwd = app()
  const { code, output } = await cli(cwd, ['add', 'dialgo'])
  assert.equal(code, 1)
  assert.match(output, /Unknown component "dialgo"/)
  assert.match(output, /dialog/)
  assert.ok(!existsSync(join(cwd, 'app')))
})

test('add with no names and no --all is an error', async () => {
  const { code, output } = await cli(app(), ['add'])
  assert.equal(code, 1)
  assert.match(output, /Name a component/)
})

test('list prints every component', async () => {
  const { code, output } = await cli(app(), ['list'])
  assert.equal(code, 0)
  assert.match(output, /^dialog$/m)
  assert.match(output, /^button$/m)
})

test('an app without TypeScript gets a warning: the copies are .gts', async () => {
  const { output } = await cli(app(), ['add', 'badge'])
  assert.match(output, /TypeScript/)
  const ts = app({ typescript: '^5.0.0' })
  assert.doesNotMatch((await cli(ts, ['add', 'badge'])).output, /TypeScript/)
})

test('unifiedDiff gives hunks with three lines of context', () => {
  const before = 'a\nb\nc\nd\ne\nf\ng\nh\n'
  const after = 'a\nb\nc\nd\nE\nf\ng\nh\n'
  assert.equal(
    unifiedDiff('x', before, after),
    '--- x (yours)\n+++ x (new)\n@@ -2,7 +2,7 @@\n b\n c\n d\n-e\n+E\n f\n g\n h\n',
  )
  assert.equal(unifiedDiff('x', before, before), '')
})

test('a path outside the app is an error, and nothing is written', async () => {
  for (const args of [
    ['add', 'badge', '--path', '../outside'],
    ['add', 'badge', '-p', '/tmp/elsewhere/..'],
  ]) {
    const cwd = app()
    const { code, output } = await cli(cwd, args)
    assert.equal(code, 1, args.join(' '))
    assert.match(output, /inside the app/)
    assert.ok(!existsSync(join(cwd, 'joinery.json')))
  }
  const cwd = app()
  writeFileSync(join(cwd, 'joinery.json'), JSON.stringify({ path: '../../..' }))
  const { code } = await cli(cwd, ['add', 'badge'])
  assert.equal(code, 1)
})

test('the install command quotes its specs for cmd.exe, which eats a bare ^', () => {
  assert.deepEqual(installCommand('pnpm', ['lucide@^0.474.0'], 'darwin'), {
    command: 'pnpm',
    args: ['add', 'lucide@^0.474.0'],
    shell: false,
  })
  assert.deepEqual(installCommand('npm', ['lucide@^0.474.0'], 'win32'), {
    command: 'npm',
    args: ['install', '"lucide@^0.474.0"'],
    shell: true,
  })
})

test('--help, -h and help print the usage; --version and -v print the version', async () => {
  for (const flag of ['--help', '-h', 'help']) {
    const { code, output } = await cli(app(), [flag])
    assert.equal(code, 0, flag)
    assert.match(output, /Usage: ember-joinery add/, flag)
  }
  for (const flag of ['--version', '-v']) {
    const { code, output } = await cli(app(), [flag])
    assert.equal(code, 0, flag)
    assert.equal(output, '1.2.0\n', flag)
  }
})

test('joinery.json records what each copy was, so an untouched old copy updates without asking', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button'])
  const config = JSON.parse(readFileSync(join(cwd, 'joinery.json'), 'utf8'))
  assert.match(config.files['components/button.gts'], /^[0-9a-f]{64}$/)
  // An older version wrote it, and the user never touched it.
  writeFileSync(target(cwd, 'components/button.gts'), 'old\n')
  config.files['components/button.gts'] = createHash('sha256').update('old\n').digest('hex')
  writeFileSync(join(cwd, 'joinery.json'), JSON.stringify(config))
  const { questions, output } = await cli(cwd, ['add', 'button', '--yes'], { isTTY: true })
  assert.deepEqual(questions, [])
  assert.match(output, /Updated .*button\.gts/)
  assert.equal(
    readFileSync(target(cwd, 'components/button.gts'), 'utf8'),
    source('components/button.gts'),
  )
  const dry = await cli(cwd, ['add', 'button', '--dry-run'])
  assert.match(dry.output, /unchanged.*button\.gts/)
})

test('--dry-run tells an untouched old copy (update) from an edited one (overwrite)', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'dialog'])
  const config = JSON.parse(readFileSync(join(cwd, 'joinery.json'), 'utf8'))
  writeFileSync(target(cwd, 'components/icon.gts'), 'old\n')
  config.files['components/icon.gts'] = createHash('sha256').update('old\n').digest('hex')
  writeFileSync(join(cwd, 'joinery.json'), JSON.stringify(config))
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  const { output } = await cli(cwd, ['add', 'dialog', '--dry-run'])
  assert.match(output, /update.*components\/icon\.gts/)
  assert.match(output, /overwrite.*components\/button\.gts/)
})

test('a skipped file keeps its record, so it still counts as edited next time', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button'])
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  await cli(cwd, ['add', 'button', '--yes'])
  const { questions } = await cli(cwd, ['add', 'button'], { isTTY: true })
  assert.equal(questions.length, 1)
})

test('--path that differs from joinery.json’s is an error', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'badge'])
  const { code, output } = await cli(cwd, ['add', 'badge', '--path', 'app/ui'])
  assert.equal(code, 1)
  assert.match(output, /joinery\.json/)
  assert.ok(!existsSync(join(cwd, 'app/ui')))
  assert.equal((await cli(cwd, ['add', 'badge', '--path', 'app/joinery'])).code, 0)
})

test('--diff and --view: a file the command doesn’t copy is an error; ./ and \\ are accepted', async () => {
  const cwd = app()
  for (const flag of ['--diff', '--view']) {
    const { code, output } = await cli(cwd, ['add', 'dialog', flag, 'nosuch.gts'])
    assert.equal(code, 1, flag)
    assert.match(output, /nosuch\.gts isn't one of the files/, flag)
  }
  await cli(cwd, ['add', 'dialog'])
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  for (const arg of [
    './components/button.gts',
    'components\\button.gts',
    'app/joinery/components/button.gts',
  ]) {
    const { code, output } = await cli(cwd, ['add', 'dialog', '--diff', arg])
    assert.equal(code, 0, arg)
    assert.match(output, /--- app\/joinery\/components\/button\.gts/, arg)
  }
})

test('line endings and a missing final newline aren’t changes', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button'])
  const file = target(cwd, 'components/button.gts')
  writeFileSync(file, source('components/button.gts').replace(/\n/g, '\r\n'))
  assert.match((await cli(cwd, ['add', 'button', '--dry-run'])).output, /unchanged/)
  writeFileSync(file, source('components/button.gts').replace(/\n$/, ''))
  assert.match((await cli(cwd, ['add', 'button', '--dry-run'])).output, /unchanged/)
  assert.equal(unifiedDiff('x', 'a\nb', 'a\nb\n'), '')
  assert.equal(unifiedDiff('x', 'a\r\nb\r\n', 'a\nb\n'), '')
})

test('a new file’s diff starts its hunk at -0,0, as patch and git apply expect', () => {
  assert.match(unifiedDiff('x', '', 'a\nb\n'), /^@@ -0,0 \+1,2 @@$/m)
})

test('an app without @ember-joinery/ember is told it needs it for the CSS', async () => {
  assert.match((await cli(app(), ['add', 'badge'])).output, /@ember-joinery\/ember.*CSS/s)
  const withEmber = app({ '@ember-joinery/ember': '^1.2.0', typescript: '^5.0.0' })
  assert.doesNotMatch((await cli(withEmber, ['add', 'badge'])).output, /@ember-joinery\/ember/)
})

test('a name that every object has is an unknown component, not an option or an item', async () => {
  for (const name of ['constructor', 'toString', '__proto__']) {
    const { code, output } = await cli(app(), ['add', name])
    assert.equal(code, 1, name)
    assert.ok(output.includes(`Unknown component "${name}"`), output.slice(0, 80))
  }
})

test('a folder of the app whose name starts with two dots is inside the app', async () => {
  const cwd = app()
  const { code } = await cli(cwd, ['add', 'badge', '--path', '..ui'])
  assert.equal(code, 0)
  assert.ok(existsSync(join(cwd, '..ui/components/badge.gts')))
  assert.equal((await cli(app(), ['add', 'badge', '--path', '..'])).code, 1)
})

test('a joinery.json with no path takes the path of the command', async () => {
  const cwd = app()
  writeFileSync(join(cwd, 'joinery.json'), '{}')
  const { code } = await cli(cwd, ['add', 'badge', '--path', 'app/ui'])
  assert.equal(code, 0)
  assert.ok(existsSync(join(cwd, 'app/ui/components/badge.gts')))
  assert.equal(JSON.parse(readFileSync(join(cwd, 'joinery.json'), 'utf8')).path, 'app/ui')
})

test('an option that is wrong prints why and the usage', async () => {
  const value = await cli(app(), ['add', 'badge', '--path'])
  assert.equal(value.code, 1)
  assert.match(value.output, /^--path needs a value\n\nUsage: /)
  const unknown = await cli(app(), ['add', 'badge', '--force'])
  assert.equal(unknown.code, 1)
  assert.match(unknown.output, /^Unknown option --force\n\nUsage: /)
})

test('no command is an error, --help after a command is not, and an unknown command is', async () => {
  const none = await cli(app(), [])
  assert.equal(none.code, 1)
  assert.match(none.output, /^Usage: /)
  const help = await cli(app(), ['add', '--help'])
  assert.equal(help.code, 0)
  assert.match(help.output, /^Usage: /)
  const unknown = await cli(app(), ['remove'])
  assert.equal(unknown.code, 1)
  assert.match(unknown.output, /^Unknown command "remove"\.\n\nUsage: /)
})

test('--diff before a component name takes no path', async () => {
  const { code, output } = await cli(app(), ['add', '--diff', 'badge'])
  assert.equal(code, 0)
  assert.match(output, /^--- app\/joinery\/components\/badge\.gts/)
})

test('--diff with nothing to change says so', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'badge'])
  assert.equal((await cli(cwd, ['add', 'badge', '--diff'])).output, 'No changes.\n')
})

test('--view without a path shows the first 5 files and counts the others', async () => {
  const { output } = await cli(app(), ['add', '--all', '--view'])
  assert.equal(output.match(/^\/\/ app\/joinery\//gm).length, 5)
  assert.match(output, /\n… and \d+ more files\.\n$/)
})

test('a second add with nothing to do says so', async () => {
  const cwd = app({ '@ember-joinery/ember': '^1.2.0', typescript: '^5.0.0' })
  await cli(cwd, ['add', 'badge'])
  assert.match((await cli(cwd, ['add', 'badge'])).output, /^Everything is up to date\.\n/)
})

test('--dry-run says when there is nothing to install', async () => {
  const cwd = app({
    '@ember-joinery/primitives': '^1.2.0',
    '@sindresorhus/is': '^8.1.0',
    lucide: '^0.474.0',
    ...peers,
  })
  const { output } = await cli(cwd, ['add', 'dialog', '--dry-run'])
  assert.match(output, /\nNo npm packages to install\.\n$/)
  assert.match(output, / {2}create {5}joinery\.json\n/)
})

test('the lockfile names the package manager, and npm is the default', async () => {
  for (const [lockfile, pm] of [
    ['yarn.lock', 'yarn'],
    ['bun.lock', 'bun'],
    ['bun.lockb', 'bun'],
    [undefined, 'npm'],
  ]) {
    const cwd = app()
    rmSync(join(cwd, 'pnpm-lock.yaml'))
    if (lockfile) writeFileSync(join(cwd, lockfile), '')
    assert.equal((await cli(cwd, ['add', 'dialog'])).installs[0].pm, pm)
  }
})

test('unifiedDiff puts changes that are far apart in hunks of their own', () => {
  const lines = Array.from({ length: 20 }, (_, i) => `${i}`)
  const after = lines.toSpliced(18, 1).toSpliced(1, 0, 'new')
  assert.equal(
    unifiedDiff('x', lines.join('\n'), after.join('\n')),
    '--- x (yours)\n+++ x (new)\n@@ -1,4 +1,5 @@\n 0\n+new\n 1\n 2\n 3\n' +
      '@@ -16,5 +17,4 @@\n 15\n 16\n 17\n-18\n 19\n',
  )
})

test('the skip report counts the files: one file, two files', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'dialog'])
  writeFileSync(target(cwd, 'components/button.gts'), 'mine\n')
  assert.match((await cli(cwd, ['add', 'dialog'])).output, /Skipped 1 changed file \(/)
  writeFileSync(target(cwd, 'components/icon.gts'), 'mine\n')
  assert.match((await cli(cwd, ['add', 'dialog'])).output, /Skipped 2 changed files \(/)
})

test('add records a copy that is the same as this version’s but has no record', async () => {
  const cwd = app()
  await cli(cwd, ['add', 'button'])
  const record = readFileSync(join(cwd, 'joinery.json'), 'utf8')
  rmSync(join(cwd, 'joinery.json'))
  await cli(cwd, ['add', 'button'])
  assert.equal(readFileSync(join(cwd, 'joinery.json'), 'utf8'), record)
})

test('--view of one file does not count the others', async () => {
  const { output } = await cli(app(), ['add', '--all', '--view', 'dialog.gts'])
  assert.doesNotMatch(output, /more files/)
})
