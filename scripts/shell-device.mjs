// What the shell scripts share (`shell-parity.mjs`, `shell-frames.mjs`): the headless Chromium,
// a server for the demo build, and the numbers that make a browser window look like the Duo.

import { createServer } from 'node:http'
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs'
import { homedir } from 'node:os'
import { dirname, extname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

export const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const DIST = join(repo, 'test-app', 'dist')

/** The headless Chromium of this Playwright version, else the newest one in the cache. */
export function chromiumPath() {
  if (process.env.SHELL_PARITY_CHROMIUM) return process.env.SHELL_PARITY_CHROMIUM
  const cache = join(homedir(), 'Library', 'Caches', 'ms-playwright')
  const { browsers } = JSON.parse(
    readFileSync(join(repo, 'node_modules', 'playwright-core', 'browsers.json'), 'utf8'),
  )
  const own = browsers.find(browser => browser.name === 'chromium-headless-shell')?.revision
  const builds = readdirSync(cache)
    .filter(name => name.startsWith('chromium_headless_shell-'))
    .sort((a, b) => Number(b.split('-')[1]) - Number(a.split('-')[1]))
    .sort((a, b) => Number(b.endsWith(`-${own}`)) - Number(a.endsWith(`-${own}`)))
  for (const build of builds) {
    for (const folder of readdirSync(join(cache, build))) {
      for (const name of ['chrome-headless-shell', 'headless_shell']) {
        const path = join(cache, build, folder, name)
        if (existsSync(path)) return path
      }
    }
  }
  throw new Error(`No headless Chromium in ${cache}`)
}

// The Duo, as measured on the device: `screen` is 466 × 678 in each posture. `viewport` is the
// outer size, so the strip is on screen. With the strip at the left, the device scrolls the
// document by the strip; a viewport of the outer size has no room to scroll, so that posture
// uses the size of the page, and the PNG is of the full document.
export const duo = (outer, inner, angle, viewport = outer) => ({
  installed: true,
  outer,
  inner,
  screen: [466, 678],
  angle,
  fine: false,
  viewport,
})

/** Runs before Joinery's scripts: `devicePosture()` computes from these numbers. */
export function fakePosture(posture) {
  globalThis.JOINERY_DEVICE_POSTURE = {
    installed: posture.installed,
    outerWidth: posture.outer[0],
    outerHeight: posture.outer[1],
    innerWidth: posture.inner[0],
    innerHeight: posture.inner[1],
    screenWidth: posture.screen[0],
    screenHeight: posture.screen[1],
    angle: posture.angle,
    finePointer: posture.fine,
  }
}

/** A static server for the demo build, with the app's page for each route. */
export function serveDemo() {
  if (!existsSync(join(DIST, 'index.html'))) {
    throw new Error(
      `No demo build in ${DIST}: run "pnpm copy && npx vite build --mode development" in test-app`,
    )
  }
  const TYPES = {
    '.js': 'text/javascript',
    '.css': 'text/css',
    '.html': 'text/html',
    '.svg': 'image/svg+xml',
    '.json': 'application/json',
    '.png': 'image/png',
    '.woff2': 'font/woff2',
  }
  const server = createServer((request, response) => {
    const path = join(DIST, decodeURIComponent(new URL(request.url, 'http://x').pathname))
    const file =
      path.startsWith(DIST) && existsSync(path) && statSync(path).isFile()
        ? path
        : join(DIST, 'index.html')
    response.writeHead(200, { 'Content-Type': TYPES[extname(file)] ?? 'application/octet-stream' })
    response.end(readFileSync(file))
  })
  return new Promise(done => server.listen(0, '127.0.0.1', () => done(server)))
}

/** Prints rows as a table with a header line. */
export function table(rows, columns) {
  if (rows.length === 0) return
  const widths = columns.map(column =>
    Math.max(column.length, ...rows.map(row => String(row[column]).length)),
  )
  const line = cells => cells.map((cell, index) => String(cell).padEnd(widths[index])).join('  ')
  console.log(line(columns))
  console.log(widths.map(width => '-'.repeat(width)).join('  '))
  for (const row of rows) console.log(line(columns.map(column => row[column])))
}
