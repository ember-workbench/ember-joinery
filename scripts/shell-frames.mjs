#!/usr/bin/env node
/* global document, requestAnimationFrame, PointerEvent, MouseEvent -- the page functions run in the browser */
// Measures how smooth the device shell of Joinery is, beside its reference: the clickable
// prototype of the shell. On the closed Duo and on the open Duo in landscape, it does the same
// taps on the two sides, and records for each tap:
//
//   delay    the time from the tap to the first frame in which the motion runs, in ms
//   clock    the time to the first frame in which the clock of the animation is past 0
//   frame    the longest time between two frames while something moves, in ms
//   layouts  how many layouts ran in the frames of the motion, after its first frame
//
// It measures the times with no throttle and with the CPU 4 times slower, and the layouts from
// a trace of the browser. Each number is the median of the runs.
//
//   node scripts/shell-frames.mjs                 each posture, each tap
//   node scripts/shell-frames.mjs --only closed   one posture
//   node scripts/shell-frames.mjs --runs 5        the number of runs for each time (default 3)
//   node scripts/shell-frames.mjs --json out.json also write each number to a file
//
// It needs the prototype at http://localhost:8787/walkthrough.html (SHELL_FRAMES_PROTOTYPE)
// and a development build of the demo in test-app/dist
// (`cd test-app && pnpm copy && npx vite build --mode development`). It serves that build.
//
// It exits with 1 when Joinery has a frame of more than 20 ms with no throttle, a layout in the
// frames of a motion, or a delay with no throttle that is more than 16 ms longer than the delay
// of the prototype.

import { writeFileSync } from 'node:fs'
import { chromium } from 'playwright-core'
import { chromiumPath, duo, fakePosture, serveDemo, table } from './shell-device.mjs'

const PROTOTYPE = process.env.SHELL_FRAMES_PROTOTYPE ?? 'http://localhost:8787/walkthrough.html'
const SHELL = '/shells/web-device-shell'
/** How long the page gets to come to rest: the longest spring, and the stagger of a set. */
const SETTLE = 1100
const MAX_FRAME = 20
const MAX_DELAY_OVER_PROTOTYPE = 16
const THROTTLES = [1, 4]

const args = process.argv.slice(2)
const option = name => (args.includes(name) ? args[args.indexOf(name) + 1] : undefined)
const only = option('--only') ?? ''
const RUNS = Number(option('--runs') ?? 3)

const POSTURES = {
  closed: { ...duo([466, 678], [382, 678], 0), stage: [466, 678] },
  'open-landscape': { ...duo([951, 669], [867, 669], 0), stage: [951, 669] },
}

// ----- In the page ---------------------------------------------------------------------------

/** A control of the Joinery example by one of its names: one that shows and takes a tap. */
const named = (...names) => `() => {
  const names = ${JSON.stringify(names)}
  const name = el => el.getAttribute('aria-label') ?? (el.querySelector('[data-jn-rail-label]') ?? el).textContent.trim()
  const live = el => {
    const set = el.closest('[data-jn-rail-set]')
    return !el.closest('[inert], [data-jn-shell-mirror]') && (!set || set.hasAttribute('data-on')) &&
      el.getBoundingClientRect().width > 0 && getComputedStyle(el).visibility === 'visible'
  }
  const all = [...document.querySelectorAll('[data-jn-app-shell] :is(button, [role="tab"])')].filter(live)
  for (const wanted of names) {
    const found = all.find(el => wanted.endsWith('*') ? name(el).startsWith(wanted.slice(0, -1)) : name(el) === wanted)
    if (found) return found
  }
}`
const query = selector => `() => document.querySelector(${JSON.stringify(selector)})`

/** The pages of the stack that shows, in the Joinery example. A page that goes out is not one. */
const PAGE = '[data-jn-shell-stack][data-active] > [data-test-jn="shell-page"]'
/** The first row of the page on top: a button that is not the Back control of the page. */
const ROW = `() => [...document.querySelectorAll(${JSON.stringify(PAGE)})].at(-1)?.querySelector('button:not([data-jn-shell-page-back])')`

/**
 * Each tap: what to tap on each side (`tap`), and the element whose motion is the answer to
 * the tap (`moves`, a selector: the element or a parent of what animates). `before` puts the
 * page in the state that the tap needs.
 */
const OPS = [
  {
    name: 'menu: open',
    prototype: { tap: query('#lead'), moves: '#menu' },
    joinery: { tap: named('Menu'), moves: '[data-jn-shell-surface][data-kind="menu"]' },
  },
  {
    name: 'menu: close',
    prototype: { tap: query('#lead'), moves: '#menu' },
    joinery: { tap: named('Menu', 'Close'), moves: '[data-jn-shell-surface][data-kind="menu"]' },
  },
  {
    name: 'tab: change',
    prototype: { tap: query('.tab[data-sec-btn="calendar"]'), moves: '#tabs .mark' },
    joinery: { tap: named('Calendar'), moves: '[data-jn-rail-tabs-mark]' },
    after: { prototype: query('.tab[data-sec-btn="posts"]'), joinery: named('Posts') },
  },
  {
    name: 'stack: push',
    prototype: { tap: query('.stack.on .pane:last-child .row[data-push]'), moves: '.stack.on' },
    joinery: { tap: ROW, moves: '[data-jn-shell-stack]' },
  },
  {
    name: 'stack: pop',
    prototype: { tap: query('#lead[aria-label="Back"]'), moves: '.stack.on' },
    joinery: { tap: named('Back to*'), moves: '[data-jn-shell-stack]' },
  },
  {
    name: 'capture: open',
    prototype: { tap: query('#camera'), moves: '#capture' },
    joinery: { tap: named('Camera'), moves: '[data-jn-shell-surface][data-kind="modal"]' },
  },
  {
    name: 'capture: step',
    prototype: { tap: query('.tab[data-step="talk"]'), moves: '#steps .mark' },
    joinery: { tap: named('Talk'), moves: '[data-jn-rail-set="modal"] [data-jn-rail-tabs-mark]' },
  },
  {
    name: 'capture: close',
    prototype: { tap: query('#cap-back'), moves: '#capture' },
    joinery: { tap: named('Close', 'Back'), moves: '[data-jn-shell-surface][data-kind="modal"]' },
  },
]

/**
 * Taps the control at the start of a frame, then looks at each frame until nothing moves. It
 * returns the time of the tap and of each frame, and for each frame how many animations run and
 * whether the motion of `moves` has moved. `null`: the side has no such control.
 */
function tapAndWatch({ tap, moves, mark, timeout }) {
  const control = new Function(`return (${tap})()`)()
  const box = control?.getBoundingClientRect()
  // A control with no box does not show: the side has no such control in this posture.
  if (!box?.width) return null
  const at = { clientX: box.left + box.width / 2, clientY: box.top + box.height / 2 }
  // On the device, a touch in the strip has <html> as its target: the shell finds the control.
  const shell = control.closest('[data-jn-app-shell][data-chrome="rail"]')
  const pageWidth = shell ? parseFloat(shell.style.getPropertyValue('--jn-shell-page-width')) : 0
  const inStrip =
    shell !== null && control.closest('[data-jn-shell-toolbar]') !== null && at.clientX > pageWidth
  const send = () => {
    const target = inStrip ? document.documentElement : control
    for (const type of ['pointerdown', 'pointerup']) {
      target.dispatchEvent(new PointerEvent(type, { ...at, bubbles: true, pointerType: 'touch' }))
    }
    // On the page, a tap ends with the mouse events and the click. In the strip, the shell sends them.
    if (inStrip) return
    for (const type of ['mousedown', 'mouseup']) {
      control.dispatchEvent(new MouseEvent(type, { ...at, bubbles: true, cancelable: true }))
    }
    control.click()
  }
  const long = []
  const observer = new PerformanceObserver(list => {
    for (const entry of list.getEntries()) long.push(Math.round(entry.duration))
  })
  observer.observe({ entryTypes: ['longtask'] })
  // A motion has an end: not the scroll timeline of the mirror, and not a loop.
  const running = () =>
    document.getAnimations().filter(animation => {
      const end = animation.effect?.getComputedTiming().endTime
      return (
        animation.playState === 'running' &&
        animation.timeline === document.timeline &&
        Number.isFinite(Number(end))
      )
    })
  return new Promise(done => {
    const frames = []
    let tapped
    let still = 0
    // The times are the times of the frames (the argument of the callback), not of the clock:
    // the tap is at the start of a frame, so a delay is a whole number of frames when no frame is late.
    const frame = now => {
      if (tapped === undefined) {
        if (mark) performance.mark('jn:tap')
        tapped = now
        send()
        return requestAnimationFrame(frame)
      }
      if (mark) performance.mark('jn:frame')
      const animations = running()
      // The motion runs in this frame (`moved`). The gate does not use "its clock is past 0"
      // (`clocked`): the browser gives an animation its start time one frame or two after its
      // start, and that is not work of the page.
      const ofMotion = animations.filter(
        animation => animation.effect?.target?.closest(moves) != null,
      )
      const moved = ofMotion.length > 0
      const clocked = ofMotion.some(animation => Number(animation.currentTime) > 0)
      frames.push({ at: now - tapped, running: animations.length, moved, clocked })
      const seen = frames.some(frame => frame.running > 0)
      still = animations.length === 0 ? still + 1 : 0
      // Nothing moves for 4 frames after a motion, or nothing moved at all in 400 ms.
      if ((seen && still >= 4) || (!seen && now - tapped > 400) || now - tapped > timeout) {
        observer.disconnect()
        return done({ frames, long })
      }
      requestAnimationFrame(frame)
    }
    requestAnimationFrame(frame)
  })
}

// ----- The numbers ---------------------------------------------------------------------------

const median = values => [...values].sort((a, b) => a - b)[Math.floor(values.length / 2)]
const round = value => Math.round(value * 10) / 10

/** The delay to the first frame of the motion, and the frame times while something runs. */
function timesOf({ frames, long }) {
  const first = frames.findIndex(frame => frame.moved)
  const from = frames.findIndex(frame => frame.running > 0)
  const to = frames.findLastIndex(frame => frame.running > 0)
  const deltas = []
  for (let index = Math.max(from, 1); index <= to; index++) {
    deltas.push(frames[index].at - frames[index - 1].at)
  }
  return {
    delay: first < 0 ? undefined : frames[first].at,
    clock: frames.find(frame => frame.clocked)?.at,
    // The first frame after the tap holds the work of the tap itself.
    tapFrame: frames[0]?.at,
    frame: deltas.length ? Math.max(...deltas) : undefined,
    over: deltas.filter(delta => delta > MAX_FRAME).length,
    long: long.length,
    first,
    to,
  }
}

/** The layouts of the trace in the frames of the motion, after the frame that starts it. */
function layoutsOf(trace, times) {
  const events = JSON.parse(trace.toString()).traceEvents
  const marks = name =>
    events
      .filter(event => event.name === name && event.cat?.includes('blink.user_timing'))
      .map(event => event.ts)
      .sort((a, b) => a - b)
  const tap = marks('jn:tap').at(-1)
  const frames = marks('jn:frame').filter(ts => ts > tap)
  if (times.first < 0 || frames.length <= times.to) return undefined
  const from = frames[times.first]
  // The frame after the last one that moves ends the motion: the layout of an end is not in it.
  const to = frames[times.to]
  return events.filter(
    event => event.name === 'Layout' && event.ph !== 'E' && event.ts >= from && event.ts < to,
  ).length
}

// ----- The two sides -------------------------------------------------------------------------

const SIDES = {
  prototype: {
    // The stage of the prototype is not the window: the window has room for it at full size.
    viewport: posture => ({ width: posture.stage[0] + 68, height: posture.stage[1] + 48 }),
    async open(page, posture) {
      await page.goto(PROTOTYPE, { waitUntil: 'load' })
      // The list of checks beside the stage is not a part of the shell.
      await page.addStyleTag({ content: '#side { display: none !important; }' })
      if (posture.stage[0] > 500)
        await page.evaluate(() => document.getElementById('b-open').click())
    },
  },
  joinery: {
    viewport: posture => ({ width: posture.viewport[0], height: posture.viewport[1] }),
    async open(page, posture, demo) {
      await page.addInitScript(fakePosture, posture)
      await page.goto(`${demo}${SHELL}`, { waitUntil: 'load' })
      await page.waitForSelector('[data-jn-app-shell][data-chrome]')
      await page.addStyleTag({
        content: '[data-demo-shell-switcher] { display: none !important; }',
      })
    },
  },
}

/** One run of each tap on one side: the result of `tapAndWatch` for each, and its trace. */
async function run(browser, side, posture, demo, { throttle, trace }) {
  const context = await browser.newContext({
    viewport: SIDES[side].viewport(posture),
    hasTouch: true,
    colorScheme: 'dark',
    reducedMotion: 'no-preference',
  })
  const page = await context.newPage()
  await SIDES[side].open(page, posture, demo)
  await page.evaluate(() => document.documentElement.classList.add('dark'))
  await page.waitForTimeout(SETTLE)
  const session = await context.newCDPSession(page)
  await session.send('Emulation.setCPUThrottlingRate', { rate: throttle })
  const results = {}
  for (const op of OPS) {
    const step = { ...op[side], mark: trace, timeout: 3000 }
    if (trace) {
      await browser.startTracing(page, { categories: ['devtools.timeline', 'blink.user_timing'] })
    }
    const watched = await page.evaluate(tapAndWatch, step)
    const buffer = trace ? await browser.stopTracing() : undefined
    if (watched) {
      const times = timesOf(watched)
      results[op.name] = { ...times, layouts: buffer ? layoutsOf(buffer, times) : undefined }
    }
    await page.waitForTimeout(SETTLE / 2)
    if (op.after) {
      await page.evaluate(tapAndWatch, { tap: op.after[side], moves: 'html', timeout: 3000 })
      await page.waitForTimeout(SETTLE / 2)
    }
  }
  await context.close()
  return results
}

/** Each number of one side in one posture: the median of the runs, for each throttle. */
async function measure(browser, side, posture, demo) {
  const numbers = {}
  for (const throttle of THROTTLES) {
    const runs = []
    for (let index = 0; index < RUNS; index++) {
      runs.push(await run(browser, side, posture, demo, { throttle, trace: false }))
    }
    for (const op of OPS) {
      const of = runs.map(run => run[op.name]).filter(Boolean)
      if (of.length === 0) continue
      const pick = key => {
        const values = of.map(result => result[key]).filter(value => value !== undefined)
        return values.length ? round(median(values)) : undefined
      }
      numbers[op.name] ??= {}
      numbers[op.name][throttle] = {
        delay: pick('delay'),
        clock: pick('clock'),
        frame: pick('frame'),
        worst: round(Math.max(...of.map(result => result.frame ?? 0))),
        over: pick('over'),
        long: pick('long'),
      }
    }
  }
  const traced = await run(browser, side, posture, demo, { throttle: 1, trace: true })
  for (const op of OPS) if (numbers[op.name]) numbers[op.name].layouts = traced[op.name]?.layouts
  return numbers
}

// ----- The run -------------------------------------------------------------------------------

const server = await serveDemo()
const demo = `http://127.0.0.1:${server.address().port}`
const browser = await chromium.launch({ executablePath: chromiumPath() })
const rows = []
const problems = []
const all = {}
try {
  for (const [name, posture] of Object.entries(POSTURES)) {
    if (only && !name.includes(only)) continue
    const prototype = await measure(browser, 'prototype', posture, demo)
    const joinery = await measure(browser, 'joinery', posture, demo)
    all[name] = { prototype, joinery }
    for (const op of OPS) {
      const show = value => (value === undefined ? 'n/a' : value)
      for (const [side, numbers] of [
        ['prototype', prototype[op.name]],
        ['joinery', joinery[op.name]],
      ]) {
        rows.push({
          posture: side === 'prototype' ? name : '',
          tap: side === 'prototype' ? op.name : '',
          side,
          'delay 1x': show(numbers?.[1].delay),
          'delay 4x': show(numbers?.[4].delay),
          'clock 1x': show(numbers?.[1].clock),
          'clock 4x': show(numbers?.[4].clock),
          'frame 1x': show(numbers?.[1].frame),
          'worst 1x': show(numbers?.[1].worst),
          'frame 4x': show(numbers?.[4].frame),
          '>20ms 4x': show(numbers?.[4].over),
          'long 4x': show(numbers?.[4].long),
          layouts: show(numbers?.layouts),
        })
      }
      const [a, b] = [prototype[op.name], joinery[op.name]]
      const problem = what => problems.push({ posture: name, tap: op.name, problem: what })
      if (!b) {
        problem('Joinery has no such control')
        continue
      }
      if (b[1].delay === undefined) problem('the motion did not start')
      if (b[1].frame > MAX_FRAME) problem(`a frame of ${b[1].frame} ms with no throttle`)
      if (b.layouts > 0) problem(`${b.layouts} layouts in the frames of the motion`)
      if (a?.[1].delay !== undefined && b[1].delay - a[1].delay > MAX_DELAY_OVER_PROTOTYPE) {
        problem(`the delay is ${round(b[1].delay - a[1].delay)} ms longer than the prototype's`)
      }
    }
    console.error(`${name}: done`)
  }
} finally {
  await browser.close()
  server.close()
}

console.log(
  `\nTimes in ms, the median of ${RUNS} runs. delay: from the tap to the first frame in which the motion runs.` +
    '\nclock: to the first frame in which the clock of its animation is past 0 (the browser starts it 1 or 2 frames later).' +
    '\nframe: the longest time between two frames of the motion (worst: in the worst run).' +
    '\n>20ms, long: the frames of more than 20 ms and the long tasks, with the CPU 4 times slower.' +
    '\nlayouts: the layouts in the frames of the motion, after its first frame.\n',
)
table(rows, Object.keys(rows[0] ?? {}))
if (option('--json')) writeFileSync(option('--json'), JSON.stringify(all, null, 2))
if (problems.length === 0) {
  console.log('\nNo problem.')
} else {
  console.log(`\n${problems.length} problems:\n`)
  table(problems, ['posture', 'tap', 'problem'])
  process.exitCode = 1
}
