// Copies the shipped skills into a repo's .claude/: `assets/skills` goes to `.claude/skills`.
import { cpSync, readdirSync } from 'node:fs'
import { dirname, join, relative } from 'node:path'
import { fileURLToPath } from 'node:url'

const assets = join(dirname(fileURLToPath(import.meta.url)), '..', 'assets')

/** @param {string} dir @returns {string[]} */
function files(dir) {
  return readdirSync(dir, { withFileTypes: true }).flatMap(e =>
    e.isDirectory() ? files(join(dir, e.name)) : [join(dir, e.name)],
  )
}

/**
 * Writes the skills into `<repo>/.claude/skills/`. It replaces older copies, and returns the paths.
 * @param {string} repo
 * @param {{ dryRun?: boolean }} [options]
 * @returns {string[]}
 */
export function install(repo, { dryRun = false } = {}) {
  const target = join(repo, '.claude')
  const written = files(assets).map(f => join(target, relative(assets, f)))
  if (!dryRun) cpSync(assets, target, { recursive: true })
  return written
}
