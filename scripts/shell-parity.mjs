#!/usr/bin/env node
/* global document, window, screen, getComputedStyle, innerWidth, Element, PointerEvent, requestAnimationFrame -- the page functions run in the browser */
/* global buttonAt, stack, scope -- the lab's own names, read in the lab's page */
// Compares the device shell of Joinery with its reference, the Duo lab, in a headless browser.
// For each posture of the device and each state of the shell, it loads the lab and the guide's
// `web-device-shell` example, and compares each named control (its rectangle, its corners,
// whether it shows, whether a tap gets to it), each open surface, and the set of the rail. Then
// it samples the motion of both sides and compares the curves.
//
//   node scripts/shell-parity.mjs                    each posture, each state, then the motion
//   node scripts/shell-parity.mjs --only closed      the postures whose name has "closed"
//   node scripts/shell-parity.mjs --no-motion        no motion check
//   node scripts/shell-parity.mjs --all              also list each difference that is by design
//
// It needs the lab at http://localhost:8787/ (SHELL_PARITY_LAB) and a development build of the
// demo in test-app/dist (`cd test-app && pnpm copy && npx vite build --mode development`). It
// serves that build itself. It saves one PNG for each side, posture and state in
// SHELL_PARITY_OUT. It prints a table of the differences, and exits with 1 when there is one.

import { createServer } from 'node:http'
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync } from 'node:fs'
import { homedir } from 'node:os'
import { dirname, extname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { chromium } from 'playwright-core'

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const LAB = process.env.SHELL_PARITY_LAB ?? 'http://localhost:8787/'
const OUT = process.env.SHELL_PARITY_OUT ?? '/Users/joegaudet/.claude/jobs/017b6227/tmp/parity'
const DIST = join(repo, 'test-app', 'dist')
const SHELL = '/shells/web-device-shell'
/** Two rectangles that differ by this many pixels or fewer are the same. */
const TOLERANCE = 1
/** How long a change of the shell takes: the longest spring, and the stagger of a set. */
const SETTLE = 1100

const args = process.argv.slice(2)
const only = args.includes('--only') ? args[args.indexOf('--only') + 1] : ''
const motion = !args.includes('--no-motion')

/** The headless Chromium of this Playwright version, else the newest one in the cache. */
function chromiumPath() {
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
const duo = (outer, inner, angle, viewport = outer) => ({
  installed: true,
  outer,
  inner,
  screen: [466, 678],
  angle,
  fine: false,
  viewport,
})
const POSTURES = {
  'closed-portrait': duo([466, 678], [382, 678], 0),
  'closed-landscape-right': duo([678, 466], [594, 466], 270),
  'closed-landscape-left': duo([678, 466], [594, 466], 90, [594, 466]),
  'open-landscape': duo([951, 669], [867, 669], 0),
  'open-portrait': duo([669, 951], [669, 869], 0),
  phone: {
    installed: false,
    outer: [390, 844],
    inner: [390, 844],
    screen: [390, 844],
    angle: 0,
    fine: false,
    viewport: [390, 844],
  },
  desktop: {
    installed: false,
    outer: [1280, 800],
    inner: [1280, 800],
    screen: [1280, 800],
    angle: 0,
    fine: true,
    viewport: [1280, 800],
  },
}

/** The controls of the shell: each one is compared by its rectangle, in each place. */
const CONTROLS = new Set(['Menu', 'Close', 'Settings', 'Account', 'Search', 'Camera'])

/**
 * The differences that are by design. Each one has its reason, and the report lists them. A
 * difference that no rule here names makes the run fail.
 */
const ACCEPTED = [
  {
    reason: "A: a desktop has Joinery's standard Button, ButtonGroup and Tabs",
    test: (where, what) =>
      where.startsWith('desktop /') &&
      (/ (x|y|w|h|radius|glass|rim)$/.test(what) || /^(chrome|context):.* shows$/.test(what)),
  },
  {
    reason:
      'B: with no strip the lab cannot reach the commands of the modal; Joinery floats them in it',
    test: (where, what) =>
      /^(open-portrait|phone|desktop) \/ (modal|context-modal)$/.test(where) &&
      (/^modal:(Flip|More|Shutter|group\(Flip\|More\)) shows$/.test(what) ||
        (where.endsWith('context-modal') && !what.startsWith('chrome:'))),
  },
]

/** Each state, as the names of the controls to press, in order, from the page. */
const STATES = {
  page: [],
  menu: ['chrome:Menu'],
  sheet: ['chrome:New post'],
  'take-over': ['chrome:Preview'],
  modal: ['chrome:Camera'],
  'context-page': ['chrome:More'],
  'context-modal': ['chrome:Camera', ':More'],
}

// ----- In the page ---------------------------------------------------------------------------

/** Runs before the lab's own scripts: the lab reads the window, so the window says "Duo". */
function fakeWindow(posture) {
  const define = (object, name, value) =>
    Object.defineProperty(object, name, { get: () => value, configurable: true })
  define(window, 'innerWidth', posture.inner[0])
  define(window, 'innerHeight', posture.inner[1])
  define(window, 'outerWidth', posture.outer[0])
  define(window, 'outerHeight', posture.outer[1])
  define(screen, 'width', posture.screen[0])
  define(screen, 'height', posture.screen[1])
  define(screen.orientation, 'angle', posture.angle)
  define(navigator, 'standalone', posture.installed)
  const real = window.matchMedia.bind(window)
  const answer = (media, matches) => ({
    media,
    matches,
    addEventListener() {},
    removeEventListener() {},
    addListener() {},
    removeListener() {},
  })
  window.matchMedia = query => {
    if (query.includes('display-mode: standalone')) return answer(query, posture.installed)
    if (query.includes('pointer: fine')) return answer(query, posture.fine)
    return real(query)
  }
}

/** Runs before Joinery's scripts: `devicePosture()` computes from these numbers. */
function fakePosture(posture) {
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

/** What the lab shows: its controls, its groups, its open surfaces and its rail set. */
function readLab() {
  const root = document.documentElement
  const KINDS = {
    pane: 'modal',
    panel: 'menu',
    takeover: 'take-over',
    sheet: 'sheet',
    menu: 'context',
  }
  const SETS = { main: 'main', panel: 'menu', pane: 'modal', none: 'none' }
  const shows = el => {
    const box = el.getBoundingClientRect()
    if (!box.width || !box.height) return false
    for (let node = el; node instanceof Element; node = node.parentElement) {
      const style = getComputedStyle(node)
      if (
        style.visibility === 'hidden' ||
        style.display === 'none' ||
        Number(style.opacity) < 0.5
      ) {
        return false
      }
    }
    return true
  }
  const measure = (el, key, active) => {
    const box = el.getBoundingClientRect()
    const radius = parseFloat(getComputedStyle(el).borderTopLeftRadius) || 0
    return {
      key,
      x: box.left,
      y: box.top,
      w: box.width,
      h: box.height,
      radius: Math.min(radius, box.width / 2, box.height / 2),
      active,
    }
  }
  const home = el => KINDS[el.closest('.surface')?.id] ?? 'chrome'
  const name = el => el.dataset.icon ?? el.dataset.act
  // A control that an open surface covers at its middle does not show, on both sides.
  const covered = el => {
    const box = el.getBoundingClientRect()
    const top = document.elementFromPoint(box.left + box.width / 2, box.top + box.height / 2)
    const over = top?.closest('.surface')
    return Boolean(over) && over !== el.closest('.surface')
  }
  const controls = [...document.querySelectorAll('[data-act]')]
    .filter(el => shows(el) && !covered(el))
    .map(el => {
      const box = el.getBoundingClientRect()
      const active = buttonAt(box.left + box.width / 2, box.top + box.height / 2) === el
      return measure(el, `${home(el)}:${name(el)}`, active)
    })
  const groups = [...document.querySelectorAll('.pill')]
    .filter(el => shows(el) && !covered(el))
    .map(el => {
      const names = [...el.querySelectorAll('[data-act]')].map(name).join('|')
      return measure(el, `${home(el)}:group(${names})`, true)
    })
  const surfaces = stack.map(({ el }) => measure(el, `surface:${KINDS[el.id]}`, scope === el))
  // The glass of each lone control and each pill, and the fade of the scroll body.
  const look = {}
  for (const el of document.querySelectorAll('.round, .pill')) {
    if (!shows(el) || covered(el) || el.closest('.surface')) continue
    const names = el.matches('.pill')
      ? `group(${[...el.querySelectorAll('[data-act]')].map(name).join('|')})`
      : name(el)
    look[`chrome:${names} glass`] = getComputedStyle(el).backdropFilter
    look[`chrome:${names} rim`] = getComputedStyle(el, '::before').padding
  }
  // How far down the content fades: the last stop of the mask, or 0 with no mask.
  const fade = getComputedStyle(document.getElementById('main')).maskImage.match(/([\d.]+)px\)$/)
  look['page fade'] = fade ? Number(fade[1]) : 0
  for (const spring of ['smooth', 'bouncy', 'calm', 'full']) {
    look[`spring ${spring}`] = getComputedStyle(root)
      .getPropertyValue(`--spring-${spring}`)
      .replace(/\s+/g, '')
      .replace(/([(,])0\./g, '$1.')
  }
  return {
    controls: [...controls, ...groups],
    surfaces,
    look,
    rail: root.classList.contains('has-rail') ? SETS[root.dataset.rail] : 'no rail',
    pageInert: scope !== document,
    pageWidth: root.classList.contains('has-rail')
      ? parseFloat(root.style.getPropertyValue('--page-w'))
      : innerWidth,
    stripLeft: root.classList.contains('rail-left'),
  }
}

/** What the Joinery example shows, with the same names as `readLab`. */
function readJoinery() {
  const shell = document.querySelector('[data-jn-app-shell]')
  if (!shell) return { controls: [], surfaces: [], rail: 'no shell', pageInert: false }
  const KINDS = { modal: 'modal', menu: 'menu', takeOver: 'take-over', sheet: 'sheet' }
  const rail = shell.getAttribute('data-chrome') === 'rail'
  const pageWidth = rail
    ? parseFloat(shell.style.getPropertyValue('--jn-shell-page-width'))
    : shell.getBoundingClientRect().width
  const stripLeft = shell.getAttribute('data-strip-side') === 'left'
  const menuOpen = shell.hasAttribute('data-overlay')
  const shows = el => {
    const box = el.getBoundingClientRect()
    if (!box.width || !box.height) return false
    for (let node = el; node instanceof Element; node = node.parentElement) {
      const style = getComputedStyle(node)
      if (
        style.visibility === 'hidden' ||
        style.display === 'none' ||
        Number(style.opacity) < 0.5
      ) {
        return false
      }
    }
    return true
  }
  const measure = (el, key, active) => {
    const box = el.getBoundingClientRect()
    const radius = parseFloat(getComputedStyle(el).borderTopLeftRadius) || 0
    return {
      key,
      x: box.left,
      y: box.top,
      w: box.width,
      h: box.height,
      radius: Math.min(radius, box.width / 2, box.height / 2),
      active,
    }
  }
  const home = el => {
    if (el.closest('[data-jn-rail-menu]')) return 'context'
    return KINDS[el.closest('[data-jn-shell-surface]')?.getAttribute('data-kind')] ?? 'chrome'
  }
  const name = el =>
    el.getAttribute('aria-label') ??
    (el.querySelector('[data-jn-rail-label]') ?? el).textContent.trim()
  // A touch in the strip has <html> as its target: the shell finds the control of the set that
  // shows by its rectangle. Each other tap gets to what is on top at that point.
  const active = el => {
    if (el.closest('[inert]')) return false
    const box = el.getBoundingClientRect()
    const x = box.left + box.width / 2
    const y = box.top + box.height / 2
    const inStrip =
      rail &&
      (stripLeft ? x < 0 || (innerWidth > pageWidth && x < innerWidth - pageWidth) : x > pageWidth)
    if (inStrip && el.closest('[data-jn-shell-toolbar]')) {
      return !menuOpen && el.closest('[data-jn-rail-set]')?.hasAttribute('data-on') === true
    }
    const top = document.elementFromPoint(x, y)
    return top !== null && (el.contains(top) || top.contains(el)) && el.contains(top)
  }
  // A control that an open surface covers at its middle does not show, on both sides.
  const SURFACE = '[data-jn-shell-surface], [data-jn-rail-menu]'
  const covered = el => {
    const box = el.getBoundingClientRect()
    const top = document.elementFromPoint(box.left + box.width / 2, box.top + box.height / 2)
    const over = top?.closest(SURFACE)
    return Boolean(over) && over !== el.closest(SURFACE)
  }
  const controls = [
    ...shell.querySelectorAll('button, a[href]:not([data-jn-app-shell-skip-link]), [role="tab"]'),
  ]
    .filter(el => !el.closest('[data-jn-shell-mirror]') && shows(el) && !covered(el))
    .map(el => measure(el, `${home(el)}:${name(el)}`, active(el)))
  const groups = [
    ...shell.querySelectorAll('[data-jn-rail-group], [data-jn-rail-tabs] [role="tablist"]'),
  ]
    .filter(el => shows(el) && !covered(el))
    .map(el => {
      const names = [...el.querySelectorAll('button, [role="tab"]')].map(name).join('|')
      return measure(el, `${home(el)}:group(${names})`, true)
    })
  const open = [...shell.querySelectorAll('[data-jn-shell-surface][data-state="open"]')]
  const surfaces = open.map((el, index) =>
    measure(
      el,
      `surface:${KINDS[el.getAttribute('data-kind')]}`,
      index === open.length - 1 && !menuOpen,
    ),
  )
  const menu = shell.querySelector('[data-jn-rail-menu][data-state="open"]')
  if (menu) surfaces.push(measure(menu, 'surface:context', true))
  const set = shell.querySelector(
    '[data-jn-shell-toolbar][data-test-jn] > [data-jn-rail-set][data-on]',
  )
  // The glass of each lone control and each pill, and the fade of the scroll body. Joinery
  // draws the blur on `::before` and the rim on `::after`.
  const look = {}
  const GLASS =
    '[data-jn-rail-group], [data-jn-rail-tabs] [role="tablist"], [data-jn-rail-button], [data-jn-rail-action]'
  for (const el of shell.querySelectorAll(GLASS)) {
    if (!shows(el) || covered(el) || el.closest(SURFACE)) continue
    if (el.parentElement.closest('[data-jn-rail-group]')) continue
    const pill = el.matches('[data-jn-rail-group], [role="tablist"]')
    const names = pill
      ? `group(${[...el.querySelectorAll('button, [role="tab"]')].map(name).join('|')})`
      : name(el)
    const own = getComputedStyle(el).backdropFilter
    look[`chrome:${names} glass`] =
      own === 'none' ? getComputedStyle(el, '::before').backdropFilter : own
    look[`chrome:${names} rim`] = getComputedStyle(el, '::after').padding
  }
  const main = shell.querySelector(':scope > [data-jn-app-shell-main]')
  const fade = main && getComputedStyle(main).maskImage.match(/([\d.]+)px\)$/)
  look['page fade'] = fade ? Number(fade[1]) : 0
  for (const spring of ['smooth', 'bouncy', 'calm', 'full']) {
    look[`spring ${spring}`] = getComputedStyle(shell)
      .getPropertyValue(`--jn-spring-${spring}`)
      .replace(/\s+/g, '')
      .replace(/([(,])0\./g, '$1.')
  }
  return {
    controls: [...controls, ...groups],
    surfaces,
    look,
    rail: rail ? (set?.getAttribute('data-jn-rail-set') ?? 'none') : 'no rail',
    pageInert: shell.querySelector(':scope > [data-jn-app-shell-main]')?.inert === true || menuOpen,
    pageWidth,
    stripLeft,
  }
}

/** A tap as a touch in the strip gives it: the events have <html> as their target. */
function tapInStrip({ x, y }) {
  for (const type of ['pointerdown', 'pointerup']) {
    document.documentElement.dispatchEvent(
      new PointerEvent(type, { clientX: x, clientY: y, bubbles: true, pointerType: 'touch' }),
    )
  }
}

// ----- The two sides -------------------------------------------------------------------------

/** A static server for the demo build, with the app's page for each route. */
function serveDemo() {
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

const SIDES = {
  lab: {
    url: () => LAB,
    init: fakeWindow,
    read: readLab,
    ready: page => page.waitForFunction(() => document.documentElement.dataset.rail !== undefined),
    // The lab's splash and its toast are not a part of the shell.
    style: '#splash, #toast { display: none !important; }',
  },
  joinery: {
    url: demo => `${demo}${SHELL}`,
    init: fakePosture,
    read: readJoinery,
    ready: page => page.waitForSelector('[data-jn-app-shell][data-chrome]'),
    // The switcher of the demo is not a part of the shell.
    style: '[data-demo-shell-switcher] { display: none !important; }',
  },
}

async function openSide(browser, side, posture, demo) {
  const [width, height] = posture.viewport
  const context = await browser.newContext({
    viewport: { width, height },
    hasTouch: !posture.fine,
    colorScheme: 'dark',
    reducedMotion: 'no-preference',
  })
  const page = await context.newPage()
  // The lab sends each load and each tap to its server's log: keep this run out of it.
  await page.route('**/report', route => route.fulfill({ status: 204, body: '' }))
  await page.addInitScript(SIDES[side].init, posture)
  await page.goto(SIDES[side].url(demo), { waitUntil: 'load' })
  await SIDES[side].ready(page)
  await page.addStyleTag({ content: SIDES[side].style })
  await page.evaluate(() => document.documentElement.classList.add('dark'))
  await page.waitForTimeout(SETTLE)
  return { context, page, side }
}

/** The control with this key. An empty home (`:More`) is the control that a tap gets to. */
async function find({ page, side }, key) {
  const { controls } = await page.evaluate(SIDES[side].read)
  const [home, name] = key.split(':')
  const matches = controls.filter(control =>
    home ? control.key === key : control.key.endsWith(`:${name}`) && control.active,
  )
  return matches.find(control => control.active) ?? matches[0]
}

async function press(target, key) {
  const control = await find(target, key)
  if (!control) return false
  const { page } = target
  const at = { x: control.x + control.w / 2, y: control.y + control.h / 2 }
  const view = page.viewportSize()
  const { pageWidth, stripLeft } = await page.evaluate(SIDES[target.side].read)
  const offScreen = at.x < 0 || at.x > view.width
  const strip = stripLeft ? at.x < Math.max(0, view.width - pageWidth) : at.x > pageWidth
  // In the strip, the device gives the tap to <html>. On the page, it is a real tap.
  if (offScreen || strip) await page.evaluate(tapInStrip, at)
  else await page.mouse.click(at.x, at.y)
  await page.waitForTimeout(SETTLE)
  return true
}

const round = value => Math.round(value * 10) / 10

/** The differences between the two readings, as rows of the table. */
function compare(where, lab, joinery) {
  const rows = []
  const row = (what, a, b) => {
    const accepted = ACCEPTED.find(rule => rule.test(where, what))?.reason ?? ''
    rows.push({ where, what, lab: String(a), joinery: String(b), accepted })
  }
  for (const key of new Set([...Object.keys(lab.look), ...Object.keys(joinery.look)])) {
    if (
      lab.look[key] !== undefined &&
      joinery.look[key] !== undefined &&
      lab.look[key] !== joinery.look[key]
    ) {
      row(key, lab.look[key], joinery.look[key])
    }
  }
  if (lab.rail !== joinery.rail) row('rail set', lab.rail, joinery.rail)
  if (lab.pageInert !== joinery.pageInert) row('page inert', lab.pageInert, joinery.pageInert)
  for (const list of ['controls', 'surfaces']) {
    const keys = new Set([...lab[list], ...joinery[list]].map(item => item.key))
    for (const key of keys) {
      const a = lab[list].find(item => item.key === key)
      const b = joinery[list].find(item => item.key === key)
      if (!a || !b) {
        row(`${key} shows`, Boolean(a), Boolean(b))
        continue
      }
      // A row of the app menu is content of the example, not a control of the shell: its
      // text and its size are the example's own. It must show, and take a tap, on both sides.
      const sides =
        key.startsWith('menu:') && !CONTROLS.has(key.split(':')[1])
          ? []
          : ['x', 'y', 'w', 'h', 'radius']
      for (const side of sides) {
        if (Math.abs(a[side] - b[side]) > TOLERANCE)
          row(`${key} ${side}`, round(a[side]), round(b[side]))
      }
      if (a.active !== b.active) row(`${key} takes a tap`, a.active, b.active)
    }
  }
  return rows
}

function table(rows, columns) {
  if (rows.length === 0) return
  const widths = columns.map(column =>
    Math.max(column.length, ...rows.map(row => String(row[column]).length)),
  )
  const line = cells => cells.map((cell, index) => String(cell).padEnd(widths[index])).join('  ')
  console.log(line(columns))
  console.log(widths.map(width => '-'.repeat(width)).join('  '))
  for (const row of rows) console.log(line(columns.map(column => row[column])))
}

// ----- The motion ----------------------------------------------------------------------------

/** Samples a number of one element on each frame for `time` ms: `[ms, value]`. */
function sampleInPage({ selector, read, time }) {
  const find = new Function(`return (${selector})()`)
  const value = new Function('el', `return (${read})(el)`)
  return new Promise(done => {
    const samples = []
    const start = performance.now()
    const frame = () => {
      const el = find()
      const now = performance.now() - start
      if (el) samples.push([Math.round(now), value(el)])
      if (now < time) requestAnimationFrame(frame)
      else done(samples)
    }
    frame()
  })
}

const SCALE = `el => new DOMMatrix(getComputedStyle(el).transform).a`
const WIDTH = `el => el.getBoundingClientRect().width`
const HEIGHT = `el => el.getBoundingClientRect().height`
const LEFT = `el => el.getBoundingClientRect().left`

/** A control by its name, in the set that shows, for each side. */
const control = name => ({
  lab: `() => [...document.querySelectorAll('[data-act]')].find(el => (el.dataset.icon ?? el.dataset.act) === ${JSON.stringify(name)} && (el.closest('.set') ? el.closest('.set').classList.contains('on') : el.getBoundingClientRect().width > 0))`,
  joinery: `() => [...document.querySelectorAll('[data-jn-rail-set][data-on] :is(button, [role="tab"])')].find(el => (el.getAttribute('aria-label') ?? (el.querySelector('[data-jn-rail-label]') ?? el).textContent.trim()) === ${JSON.stringify(name)})`,
})
const surface = (lab, joinery) => ({
  lab: `() => document.getElementById(${JSON.stringify(lab)})`,
  joinery: `() => document.querySelector(${JSON.stringify(joinery)})`,
})

/**
 * Each motion: what starts it, what to sample, and what its curve must be. `bounce`: it goes
 * past its end (the bouncy spring). No `bounce`: it must not (the full and the calm springs).
 */
const MOTIONS = [
  {
    name: 'press: the control goes down',
    hold: 'chrome:Calendar',
    of: control('Calendar'),
    read: SCALE,
    time: 400,
    bounce: false,
  },
  {
    name: 'press: the control springs back',
    release: 'chrome:Calendar',
    of: control('Calendar'),
    read: SCALE,
    time: 900,
    bounce: true,
  },
  {
    name: 'set change: a control of the new set grows',
    press: 'chrome:Menu',
    of: control('Settings'),
    read: SCALE,
    time: 1000,
    bounce: true,
  },
  {
    name: 'set change: a kept control does not move',
    from: ['chrome:Menu'],
    press: 'chrome:Menu',
    of: control('Camera'),
    read: SCALE,
    time: 600,
    bounce: false,
    still: true,
  },
  // With no strip, the lab's press uses the bouncy curve also on the way down.
  {
    name: 'no strip: the control goes down',
    posture: 'phone',
    hold: 'chrome:Calendar',
    of: control('Calendar'),
    read: SCALE,
    time: 400,
    bounce: true,
  },
  {
    name: 'no strip: the control springs back',
    posture: 'phone',
    release: 'chrome:Calendar',
    of: control('Calendar'),
    read: SCALE,
    time: 900,
    bounce: true,
  },
  {
    name: 'sheet: it grows from its button',
    press: 'chrome:New post',
    of: surface('sheet', '[data-jn-shell-surface][data-kind="sheet"]'),
    read: HEIGHT,
    time: 800,
    bounce: false,
  },
  {
    name: 'sheet: it closes on the calm curve',
    from: ['chrome:New post'],
    press: 'sheet:Close',
    of: surface('sheet', '[data-jn-shell-surface][data-kind="sheet"]'),
    read: HEIGHT,
    time: 330,
    bounce: false,
  },
  {
    name: 'modal: it fills the screen with no bounce',
    press: 'chrome:Camera',
    of: surface('pane', '[data-jn-shell-surface][data-kind="modal"]'),
    read: WIDTH,
    time: 800,
    bounce: false,
  },
  {
    name: 'menu card: it comes from the left',
    press: 'chrome:Menu',
    of: surface('panel', '[data-jn-shell-surface][data-kind="menu"]'),
    read: LEFT,
    time: 800,
    bounce: false,
  },
  {
    name: 'context menu: it grows from its group with a bounce',
    press: 'chrome:More',
    of: surface('menu', '[data-jn-rail-menu]'),
    read: WIDTH,
    time: 900,
    bounce: true,
  },
]

/** The start, the end, the peak past the end, and when the curve gets to its end and stays. */
function curveOf(samples) {
  const values = samples.map(([, value]) => value)
  const start = values[0]
  const end = values.at(-1)
  const span = Math.abs(end - start) || 1
  const past = Math.max(...values.map(value => (end >= start ? value - end : end - value)))
  const last = samples.findLast(([, value]) => Math.abs(value - end) > span * 0.02)
  return {
    start: round(start),
    end: round(end),
    overshoot: round((past / span) * 100),
    settles: last ? last[0] : 0,
  }
}

async function holdOrPress(target, step) {
  const key = step.hold ?? step.release ?? step.press
  const found = await find(target, key)
  if (!found) throw new Error(`${target.side}: no control ${key}`)
  const at = { x: found.x + found.w / 2, y: found.y + found.h / 2 }
  const type = step.hold
    ? ['pointerdown']
    : step.release
      ? ['pointerup']
      : ['pointerdown', 'pointerup']
  // The start of the motion and the first sample are in one task of the page.
  return target.page.evaluate(
    async ({ at, type, sample, sampleSource }) => {
      // In the strip (off the page), the device gives the touch to <html>. On the page, the
      // touch has the element under it as its target, and a tap ends with a click.
      const under = document.elementFromPoint(at.x, at.y)
      const strip = document.querySelector(
        '#rail, [data-jn-shell-toolbar][data-chrome="rail"][data-test-jn]',
      )
      const target = !under || strip?.contains(under) ? document.documentElement : under
      for (const name of type) {
        target.dispatchEvent(
          new PointerEvent(name, {
            clientX: at.x,
            clientY: at.y,
            bubbles: true,
            pointerType: 'touch',
          }),
        )
      }
      if (type.length === 2 && target !== document.documentElement)
        target.closest('button, a, [role="tab"]')?.click()
      return new Function(`return (${sampleSource})`)()(sample)
    },
    {
      at,
      type,
      sample: { selector: step.of[target.side], read: step.read, time: step.time },
      sampleSource: sampleInPage.toString(),
    },
  )
}

async function checkMotion(browser, demo) {
  const rows = []
  const differences = []
  let targets
  for (const step of MOTIONS) {
    // A release goes on from the hold before it. Each other motion starts from a new page.
    if (!step.release) {
      await Promise.all((targets ?? []).map(target => target.context.close()))
      const posture = POSTURES[step.posture ?? 'closed-portrait']
      targets = await Promise.all(
        ['lab', 'joinery'].map(side => openSide(browser, side, posture, demo)),
      )
      for (const key of step.from ?? []) for (const target of targets) await press(target, key)
    }
    const [lab, joinery] = await Promise.all(targets.map(target => holdOrPress(target, step)))
    const a = curveOf(lab)
    const b = curveOf(joinery)
    rows.push({ motion: step.name, side: 'lab', ...a }, { motion: '', side: 'joinery', ...b })
    const problem = what =>
      differences.push({
        where: 'motion',
        what: `${step.name}: ${what}`,
        lab: JSON.stringify(a),
        joinery: JSON.stringify(b),
        accepted: '',
      })
    if (step.still) {
      if (b.start !== b.end || b.overshoot > 1) problem('the control moves')
      continue
    }
    for (const [side, curve] of [
      ['lab', a],
      ['joinery', b],
    ]) {
      if (step.bounce && curve.overshoot < 3) problem(`${side} has no bounce`)
      if (!step.bounce && curve.overshoot > 1) problem(`${side} goes past its end`)
    }
    // A place is the same within 2% of the way that the motion goes.
    const way = Math.abs(a.end - a.start)
    if (Math.abs(a.start - b.start) > 0.02 * way + 0.01) problem('the start is not the same')
    if (Math.abs(a.end - b.end) > 0.02 * way + 0.01) problem('the end is not the same')
    // One frame is 16 ms: a time is the same within 10% and two frames.
    if (Math.abs(a.settles - b.settles) > 0.1 * a.settles + 34)
      problem('the duration is not the same')
  }
  await Promise.all((targets ?? []).map(target => target.context.close()))
  console.log(
    '\nMotion (closed portrait, but "no strip": a phone). overshoot: % of the way, past the end. settles: ms.\n',
  )
  table(rows, ['motion', 'side', 'start', 'end', 'overshoot', 'settles'])
  return differences
}

// ----- The run -------------------------------------------------------------------------------

mkdirSync(OUT, { recursive: true })
const server = await serveDemo()
const demo = `http://127.0.0.1:${server.address().port}`
const browser = await chromium.launch({ executablePath: chromiumPath() })
const differences = []
const pngs = []
try {
  for (const [name, posture] of Object.entries(POSTURES)) {
    if (only && !name.includes(only)) continue
    for (const [state, presses] of Object.entries(STATES)) {
      const targets = await Promise.all(
        ['lab', 'joinery'].map(side => openSide(browser, side, posture, demo)),
      )
      const readings = {}
      for (const target of targets) {
        for (const key of presses) {
          if (!(await press(target, key))) {
            const where = `${name} / ${state}`
            const what = `${target.side}: no control ${key} to press`
            const accepted = ACCEPTED.find(rule => rule.test(where, what))?.reason ?? ''
            differences.push({ where, what, lab: '', joinery: '', accepted })
          }
        }
        readings[target.side] = await target.page.evaluate(SIDES[target.side].read)
        const path = join(OUT, `${target.side}-${name}-${state}.png`)
        await target.page.screenshot({ path, fullPage: posture.viewport !== posture.outer })
        pngs.push(path)
        await target.context.close()
      }
      differences.push(...compare(`${name} / ${state}`, readings.lab, readings.joinery))
    }
    console.error(`${name}: done`)
  }
  if (motion && !only) differences.push(...(await checkMotion(browser, demo)))
} finally {
  await browser.close()
  server.close()
}

console.log(`\n${pngs.length} PNG files in ${OUT}`)
const open = differences.filter(difference => !difference.accepted)
const accepted = differences.filter(difference => difference.accepted)
if (accepted.length > 0) {
  console.log(`\n${accepted.length} differences by design:\n`)
  const reasons = [...new Set(accepted.map(difference => difference.accepted))]
  for (const reason of reasons) {
    console.log(
      `  ${accepted.filter(difference => difference.accepted === reason).length}  ${reason}`,
    )
  }
  if (args.includes('--all')) table(accepted, ['where', 'what', 'lab', 'joinery'])
  else console.log('\n  (--all lists each one)')
}
if (open.length === 0) {
  console.log('\nNo other difference.')
} else {
  console.log(`\n${open.length} differences (tolerance ${TOLERANCE} px):\n`)
  table(open, ['where', 'what', 'lab', 'joinery'])
  process.exitCode = 1
}
