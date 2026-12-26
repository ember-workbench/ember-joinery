import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, waitUntil } from '@ember/test-helpers'
import type { TOC } from '@ember/component/template-only'
import { modifier } from 'ember-modifier'
import { Drawer, type DrawerDirection, type SnapPoint } from '@ember-joinery/primitives/drawer'
import { DrawerHarness, the } from '@ember-joinery/test-support'

// What a drag does, step by step. The drawer reads the time from Date.now, so the tests set it.

/** Lays a headless drawer out against its edge. */
const PanelStyles = <template>
  <style>
    .drag-panel {
      position: fixed;
      inset: 0;
      width: 100vw;
      height: 100vh;
      margin: 0;
      padding: 0;
      border: 0;
    }
  </style>
</template>

interface Case {
  direction?: DrawerDirection
  snapPoints?: SnapPoint[]
  active?: SnapPoint
  fadeFromIndex?: number
  dismissible?: boolean
  sequential?: boolean
  scale?: boolean
}

class Clock {
  #now = Date.now
  time = this.#now.call(Date)

  constructor() {
    Date.now = () => this.time
  }

  restore(): void {
    Date.now = this.#now
  }
}

/** Two decimals, so a pixel that the layout rounds doesn't matter. */
const round = (text: string): string =>
  text.replace(/-?\d+\.\d+/g, number => String(Math.round(Number(number) * 100) / 100))

/** What each drag did, one line for each move and one for the release. */
const DRAGGED: Record<string, string[]> = {
  'bottom, let go near': [
    '0.05',
    'at 0.05 fade 0.95',
    '0.10',
    'at 0.10 fade 0.9',
    'released true open ',
  ],
  'bottom, let go far': [
    '0.05',
    'at 0.05 fade 0.95',
    '0.30',
    'at 0.30 fade 0.7',
    'released false closed',
  ],
  'bottom, let go fast': [
    '0.05',
    'at 0.05 fade 0.95',
    '0.10',
    'at 0.10 fade 0.9',
    'released false closed',
  ],
  'bottom, past open': ['at 0.00', 'at 0.00', 'released undefined open '],
  'bottom, back up': ['0.10', 'at 0.10 fade 0.9', 'at -0.02 fade 0.9', 'released true open '],
  'top, let go near': [
    '0.05',
    'at -0.05 fade 0.95',
    '0.10',
    'at -0.10 fade 0.9',
    'released true open ',
  ],
  'top, let go far': [
    '0.05',
    'at -0.05 fade 0.95',
    '0.30',
    'at -0.30 fade 0.7',
    'released false closed',
  ],
  'top, past open': ['0.10', 'at -0.10 fade 0.9', 'at 0.02 fade 0.9', 'released true open '],
  'left, let go near': [
    '0.05',
    'at -0.05 fade 0.95',
    '0.10',
    'at -0.10 fade 0.9',
    'released true open ',
  ],
  'left, let go far': ['0.30', 'at -0.30 fade 0.7', 'released false closed'],
  'left, past open': ['at 0.02', 'released true open '],
  'right, let go near': [
    '0.05',
    'at 0.05 fade 0.95',
    '0.10',
    'at 0.10 fade 0.9',
    'released true open ',
  ],
  'right, let go fast': ['0.10', 'at 0.10 fade 0.9', 'released false closed'],
  'scaled, bottom': [
    '0.05',
    'at 0.05 fade 0.95 scale(0.98) translate3d(0px, 13.3px, 0px)',
    '0.50',
    'at 0.50 fade 0.5 scale(0.99) translate3d(0px, 7px, 0px)',
    'released false closed',
  ],
  'scaled, left': [
    '0.10',
    'at -0.10 fade 0.9 scale(0.98) translate3d(12.6px, 0px, 0px)',
    '0.20',
    'at -0.20 fade 0.8 scale(0.99) translate3d(11.2px, 0px, 0px)',
    'released true open ',
  ],
  'not dismissible': ['at 0.00', 'released undefined open '],
  'snap, down one': [
    '0.20',
    'at 0.10 fade 0.8',
    '0.90',
    'at 0.45 fade 0.1',
    'released true open 0.5',
  ],
  'snap, down two': ['1.40', 'at 0.70 fade -0.4', 'released true open 0.25'],
  'snap, stays at the last': [
    '0.10',
    'at 0.05 fade 0.9',
    '0.20',
    'at 0.10 fade 0.8',
    'released true open 1',
  ],
  'snap, past the last': ['at 0.00', 'released undefined open 1'],
  'snap, up one': ['0.80', 'at 0.40 fade 0.2', '0.20', 'at 0.10 fade 0.8', 'released true open 1'],
  'snap, up at a swipe': ['at 0.65', 'released true open 0.5'],
  'snap, down at a swipe': ['0.20', 'at 0.10 fade 0.8', 'released true open 0.5'],
  'snap, swiped past the last': [
    '0.20',
    'at 0.10 fade 0.8',
    '0.00',
    'at 0.10 fade 1',
    'released true open 1',
  ],
  'snap, closed at a swipe': ['at 0.85', 'released false closed'],
  'snap, flung open': ['at 0.65', 'released true open 1'],
  'snap, flung closed': ['0.20', 'at 0.10 fade 0.8', 'released false closed'],
  'snap, not flung, at less than 2px a millisecond': [
    '0.40',
    'at 0.20 fade 0.6',
    'released true open 0.5',
  ],
  'snap, flung, at more than 2px a millisecond': [
    '0.50',
    'at 0.25 fade 0.5',
    'released false closed',
  ],
  'snap, not dismissible, swiped at the first': ['at 0.75', 'released true open 0.25'],
  'snap, sequential': ['0.20', 'at 0.10 fade 0.8', 'released true open 0.5'],
  'snap, sequential, up': ['at 0.65', 'released true open 0.5'],
  'snap, not dismissible, flung': ['0.20', 'at 0.10 fade 0.8', 'released true open 0.25'],
  'snap, not dismissible, swiped': ['at 0.50', 'released true open 0.25'],
  'snap, not dismissible, first': ['at 0.75', 'released true open 0.25'],
  'snap, not dismissible, far': [
    '0.80',
    'at 0.40 fade 0.2',
    'at 0.40 fade 0.2',
    'released true open 0.5',
  ],
  'snap, top': ['0.20', 'at -0.10 fade 0.8', '0.90', 'at -0.45 fade 0.1', 'released true open 0.5'],
  'snap, top, past the last': ['at 0.00', 'released undefined open 1'],
  'snap, right': ['1.00', 'at 0.60 fade 0', '0.40', 'at 0.20 fade 0.6', 'released true open 1'],
  'snap, left, swiped': ['1.00', 'at -0.60 fade 0', 'released true open 0.25'],
  'snap, fades from the second': ['at 0.25', 'at 0.40', 'released true open 0.5'],
  'snap, fades at the second': [
    '0.40',
    'at 0.60 fade 0.6',
    '0.00',
    'at 0.40 fade 1',
    'released true open 0.5',
  ],
  'snap, fades below the second': [
    '0.60',
    'at 0.65 fade 0.4',
    '1.00',
    'at 0.85 fade 0',
    'released true open 0.25',
  ],
  'snap, scaled': [
    '0.50',
    'at 0.25 fade 0.5 scale(0.99) translate3d(0px, 7px, 0px)',
    'released true open 0.5',
  ],
}

/** Whether each move drags the drawer, and how far. */
const MOVED: Record<string, string> = {
  'bottom across': 'stays 0, stays 0, stays 0',
  'bottom along': 'drags 1, drags 30, drags 30',
  'bottom both': 'drags 2, drags 40',
  'bottom back': 'stays 0, stays 0',
  'bottom backAcross': 'stays 0, stays 0',
  'top across': 'stays 0, stays 0, stays 0',
  'top along': 'stays 0, stays 0, stays 0',
  'top both': 'stays 0, stays 0',
  'top back': 'drags -1, drags -30',
  'top backAcross': 'stays 0, stays 0',
  'left across': 'drags 0, drags 11, drags 11',
  'left along': 'stays 0, stays 0, stays 0',
  'left both': 'drags 0, drags 14',
  'left back': 'stays 0, drags -30',
  'left backAcross': 'drags -1, drags -30',
  'right across': 'drags 1, drags 30, drags 30',
  'right along': 'stays 0, stays 0, stays 0',
  'right both': 'stays 0, drags 40',
  'right back': 'stays 0, drags -11',
  'right backAcross': 'drags 0, drags -11',
}

/** Whether a drag starts, for each place and moment. */
const STARTED: Record<string, string> = {
  'bottom just opened': 'stays 0, stays 0',
  'bottom select': 'stays 0, stays 0',
  'bottom title': 'drags 20, drags 40',
  'bottom selected text': 'stays 0, stays 0',
  'bottom scrolled': 'stays 0, stays 0',
  'bottom scrolled a moment ago': 'stays 0, stays 0',
  'bottom scrolled long ago': 'drags 20, drags 40',
  'top just opened': 'stays 0, stays 0',
  'top select': 'stays 0, stays 0',
  'top title': 'drags -20, drags -40',
  'top selected text': 'stays 0, stays 0',
  'top scrolled': 'stays 0, stays 0',
  'top scrolled a moment ago': 'stays 0, stays 0',
  'top scrolled long ago': 'drags -20, drags -40',
  'right just opened': 'drags 20, drags 40',
  'right select': 'stays 0, stays 0',
  'right title': 'drags 20, drags 40',
  'right selected text': 'drags 20, drags 40',
  'right scrolled': 'drags 20, drags 40',
  'right scrolled a moment ago': 'drags 20, drags 40',
  'right scrolled long ago': 'drags 20, drags 40',
}

/** The drawer's height and its bottom, as parts of the window, after each resize. */
const KEYBOARD: Record<string, string[]> = {
  short: [
    '0.6: height own bottom 0.00',
    '1: height 0.30 bottom 0.00',
    '0.6: height 0.30 bottom 0.40',
    '0.55: height 0.30 bottom 0.45',
    '0.2: height 0.17 bottom 0.80',
    '1: height 0.97 bottom 0.00',
  ],
  tall: [
    '0.6: height own bottom 0.00',
    '1: height 0.90 bottom 0.00',
    '0.6: height 0.50 bottom 0.40',
    '0.55: height 0.50 bottom 0.45',
    '0.2: height 0.17 bottom 0.80',
    '1: height 0.97 bottom 0.00',
  ],
  'short, fixed': [
    '0.6: height own bottom 0.00',
    '1: height 0.30 bottom 0.00',
    '0.6: height 0.30 bottom 0.40',
    '0.55: height 0.30 bottom 0.45',
    '0.2: height 0.30 bottom 0.80',
    '1: height 0.30 bottom 0.00',
  ],
  'tall, fixed': [
    '0.6: height own bottom 0.00',
    '1: height 0.90 bottom 0.00',
    '0.6: height 0.50 bottom 0.40',
    '0.55: height 0.05 bottom 0.45',
    '0.2: height 0.90 bottom 0.80',
    '1: height 0.90 bottom 0.00',
  ],
  snap: [
    '0.6: height own bottom 0.00',
    '1: height 1.00 bottom 0.00',
    '0.6: height 0.60 bottom 0.40',
    '0.55: height 0.55 bottom 0.45',
    '0.2: height 0.20 bottom 0.00',
    '1: height 0.20 bottom 0.00',
  ],
}

/** Sets a style that the test makes. */
const styled = modifier((element: HTMLElement, [style]: [string]) => {
  element.style.cssText = style
})

module('Integration | primitives | drawer | a drag, step by step', function (hooks) {
  setupRenderingTest(hooks)

  let clock: Clock
  hooks.beforeEach(function () {
    clock = new Clock()
  })
  hooks.afterEach(function () {
    clock.restore()
  })

  /** Drags by each of `moves` (a part of the window, positive toward closed), then lets go. */
  async function drag(options: Case, moves: number[], ms: number): Promise<string[]> {
    const steps: string[] = []
    let released: boolean | undefined
    const onDrag = (_: PointerEvent, percentage: number) => steps.push(percentage.toFixed(2))
    const onRelease = (_: PointerEvent, open: boolean) => (released = open)
    await render(
      <template>
        <PanelStyles />
        <div data-vaul-drawer-wrapper data-test-wrapper>Page</div>
        <Drawer
          @direction={{options.direction}}
          @snapPoints={{options.snapPoints}}
          @defaultActiveSnapPoint={{options.active}}
          @fadeFromIndex={{options.fadeFromIndex}}
          @dismissible={{options.dismissible}}
          @snapToSequentialPoint={{options.sequential}}
          @shouldScaleBackground={{options.scale}}
          @onDrag={{onDrag}}
          @onRelease={{onRelease}}
          as |d|
        >
          <d.Trigger>Open</d.Trigger>
          <d.Overlay />
          <d.Content class="drag-panel"><d.Title>Drag me</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    drawer.finishAnimations()
    clock.time += 1000
    const content = drawer.content!
    const vertical = drawer.side === 'top' || drawer.side === 'bottom'
    const sign = drawer.side === 'bottom' || drawer.side === 'right' ? 1 : -1
    const length = vertical ? window.innerHeight : window.innerWidth
    const send = (type: string, moved: number) => {
      const at = 500 + moved * length * sign
      content.dispatchEvent(
        new PointerEvent(type, {
          bubbles: true,
          clientX: vertical ? 10 : at,
          clientY: vertical ? at : 10,
          pointerType: 'mouse',
        }),
      )
    }
    send('pointerdown', 0)
    for (const moved of moves) {
      send('pointermove', moved)
      const offset = new DOMMatrixReadOnly(getComputedStyle(content).transform)
      const at = (vertical ? offset.m42 : offset.m41) / length
      const fade = drawer.overlay?.style.opacity
      const wrapper = document.querySelector<HTMLElement>('[data-test-wrapper]')!
      steps.push(
        `at ${at.toFixed(2)}${fade ? ` fade ${round(fade)}` : ''}${options.scale ? ` ${round(wrapper.style.transform)}` : ''}`,
      )
    }
    clock.time += ms
    send('pointerup', moves.at(-1) ?? 0)
    await settled()
    steps.push(
      `released ${released} ${drawer.isOpen ? `open ${drawer.activeSnapPoint ?? ''}` : 'closed'}`,
    )
    return steps
  }

  test('below the first snap point, @onDrag hears how far toward closed it is', async function () {
    const options = { snapPoints: [0.5, 1], active: 0.5, fadeFromIndex: 0 }
    const down = await drag(options, [0.1, 0.25], 5000)
    await the(down).should.deep.equal([
      '0.20',
      'at 0.60 fade 0.8',
      '0.50',
      'at 0.75 fade 0.5',
      'released true open 0.5',
    ])
    const right = await drag({ ...options, direction: 'right' }, [0.1], 5000)
    await the(right.slice(0, 2)).should.deep.equal(['0.20', 'at 0.60 fade 0.8'])
    const top = await drag({ ...options, direction: 'top' }, [0.1], 5000)
    await the(top.slice(0, 2)).should.deep.equal(['0.20', 'at -0.60 fade 0.8'])
  })

  test('let go at a snap point, the page behind goes back to its scale', async function () {
    const wrapper = () => document.querySelector<HTMLElement>('[data-test-wrapper]')!
    const first: Case = { snapPoints: [0.5, 1], active: 0.5, fadeFromIndex: 0, scale: true }
    const cases: Case[] = [
      first,
      { ...first, active: 1 },
      { ...first, direction: 'left' },
      { snapPoints: [0.5, 1], active: 1, scale: true },
    ]
    for (const options of cases) {
      await drag(options, [], SLOW)
      const { transform, borderRadius } = wrapper().style
      const steps = await drag(options, [0.1], SLOW)
      await the(steps.at(-1)).should.equal(`released true open ${options.active}`)
      await the(wrapper().style.transform).should.equal(transform)
      await the(wrapper().style.borderRadius).should.equal(borderRadius)
      await the(wrapper().style.transitionProperty).should.equal('transform, border-radius')
    }
    await drag(first, [0.1], 100)
    await the(wrapper().style.transform).should.equal('')
  })

  test('a drag that closes a drawer with snap points tells @onRelease that it closed', async function () {
    const options = { snapPoints: [0.25, 1] }
    const swiped = await drag({ ...options, active: 0.25 }, [0.1], 100)
    await the(swiped.at(-1)).should.equal('released false closed')
    const flung = await drag({ ...options, active: 1 }, [0.1], 10)
    await the(flung.at(-1)).should.equal('released false closed')
  })

  const SNAP: Case = { snapPoints: [0.25, 0.5, 1] }
  const SLOW = 5000

  /** Each drag: its drawer, its moves toward closed, and how long until it lets go. */
  const DRAGS: Record<string, [options: Case, moves: number[], ms: number]> = {
    'bottom, let go near': [{}, [0.05, 0.1], SLOW],
    'bottom, let go far': [{}, [0.05, 0.3], SLOW],
    'bottom, let go fast': [{}, [0.05, 0.1], 10],
    'bottom, past open': [{}, [-0.05, -0.3], SLOW],
    'bottom, back up': [{}, [0.1, -0.1], 10],
    'top, let go near': [{ direction: 'top' }, [0.05, 0.1], SLOW],
    'top, let go far': [{ direction: 'top' }, [0.05, 0.3], SLOW],
    'top, past open': [{ direction: 'top' }, [0.1, -0.1], SLOW],
    'left, let go near': [{ direction: 'left' }, [0.05, 0.1], SLOW],
    'left, let go far': [{ direction: 'left' }, [0.3], SLOW],
    'left, past open': [{ direction: 'left' }, [-0.1], SLOW],
    'right, let go near': [{ direction: 'right' }, [0.05, 0.1], SLOW],
    'right, let go fast': [{ direction: 'right' }, [0.1], 10],
    'scaled, bottom': [{ scale: true }, [0.05, 0.5], SLOW],
    'scaled, left': [{ scale: true, direction: 'left' }, [0.1, 0.2], SLOW],
    'not dismissible': [{ dismissible: false }, [0.3], SLOW],
    'snap, down one': [{ ...SNAP, active: 1 }, [0.1, 0.45], SLOW],
    'snap, down two': [{ ...SNAP, active: 1 }, [0.7], SLOW],
    'snap, stays at the last': [{ ...SNAP, active: 1 }, [0.05, 0.1], SLOW],
    'snap, past the last': [{ ...SNAP, active: 1 }, [-0.1], SLOW],
    'snap, up one': [{ ...SNAP, active: 0.5 }, [-0.1, -0.4], SLOW],
    'snap, up at a swipe': [{ ...SNAP, active: 0.25 }, [-0.1], 100],
    'snap, down at a swipe': [{ ...SNAP, active: 1 }, [0.1], 100],
    'snap, swiped past the last': [{ ...SNAP, active: 1 }, [0.1, -0.1], 100],
    'snap, closed at a swipe': [{ ...SNAP, active: 0.25 }, [0.1], 100],
    'snap, flung open': [{ ...SNAP, active: 0.25 }, [-0.1], 10],
    'snap, flung closed': [{ ...SNAP, active: 1 }, [0.1], 10],
    'snap, not flung, at less than 2px a millisecond': [{ ...SNAP, active: 1 }, [0.2], 150],
    'snap, flung, at more than 2px a millisecond': [{ ...SNAP, active: 1 }, [0.25], 90],
    'snap, not dismissible, swiped at the first': [
      { ...SNAP, active: 0.25, dismissible: false },
      [0.1],
      100,
    ],
    'snap, sequential': [{ ...SNAP, active: 1, sequential: true }, [0.1], 10],
    'snap, sequential, up': [{ ...SNAP, active: 0.25, sequential: true }, [-0.1], 10],
    'snap, not dismissible, flung': [{ ...SNAP, active: 1, dismissible: false }, [0.1], 10],
    'snap, not dismissible, swiped': [{ ...SNAP, active: 0.5, dismissible: false }, [0.1], 100],
    'snap, not dismissible, first': [{ ...SNAP, active: 0.25, dismissible: false }, [0.1], SLOW],
    'snap, not dismissible, far': [{ ...SNAP, active: 1, dismissible: false }, [0.4, 0.6], SLOW],
    'snap, top': [{ ...SNAP, active: 1, direction: 'top' }, [0.1, 0.45], SLOW],
    'snap, top, past the last': [{ ...SNAP, active: 1, direction: 'top' }, [-0.1], SLOW],
    'snap, right': [{ ...SNAP, active: 0.5, direction: 'right' }, [0.1, -0.3], SLOW],
    'snap, left, swiped': [{ ...SNAP, active: 0.5, direction: 'left' }, [0.1], 300],
    'snap, fades from the second': [{ ...SNAP, active: 1, fadeFromIndex: 1 }, [0.25, 0.4], SLOW],
    'snap, fades at the second': [{ ...SNAP, active: 0.5, fadeFromIndex: 1 }, [0.1, -0.1], SLOW],
    'snap, fades below the second': [
      { ...SNAP, active: 0.25, fadeFromIndex: 1 },
      [-0.1, 0.1],
      SLOW,
    ],
    'snap, scaled': [{ ...SNAP, active: 1, scale: true }, [0.25], SLOW],
  }

  test('each kind of drag moves, fades, scales and lets go as it did', async function () {
    const seen: Record<string, string[]> = {}
    for (const [name, [options, moves, ms]] of Object.entries(DRAGS)) {
      seen[name] = await drag(options, moves, ms)
    }
    await the(seen).should.deep.equal(DRAGGED)
  })

  /** Sends pointer events at these places to a drawer, and gives how far it moved after each. */
  function press(drawer: DrawerHarness, from: Element, places: [x: number, y: number][]): string {
    const send = (type: string, [x, y]: [number, number], pointerType = 'mouse') =>
      from.dispatchEvent(
        new PointerEvent(type, { bubbles: true, clientX: x, clientY: y, pointerType }),
      )
    send('pointerdown', [500, 500])
    const seen = places.map(([x, y]) => {
      send('pointermove', [500 + x, 500 + y])
      return `${drawer.isDragging ? 'drags' : 'stays'} ${Math.round(drawer.offset)}`
    })
    clock.time += 300
    send('pointerup', [500, 500])
    return seen.join(', ')
  }

  const Inside = <template>
    <PanelStyles />
    <Drawer @direction={{@direction}} @scrollLockTimeout={{1000}} as |d|>
      <d.Trigger>Open</d.Trigger>
      <d.Content class="drag-panel">
        <d.Title data-test-title>Drag me</d.Title>
        <select aria-label="Size" data-test-select><option>One</option></select>
        <div data-test-scroller style="height: 100px; overflow: auto; user-select: text"><div
            style="height: 400px"
          >Long</div></div>
      </d.Content>
    </Drawer>
  </template> satisfies TOC<{ Args: { direction?: DrawerDirection } }>

  test('a move must go along its axis, and past a threshold, to drag it', async function () {
    const seen: Record<string, string> = {}
    for (const direction of ['bottom', 'top', 'left', 'right'] as const) {
      await render(<template><Inside @direction={{direction}} /></template>)
      const drawer = new DrawerHarness()
      await drawer.open()
      drawer.finishAnimations()
      clock.time += 1000
      const moves: Record<string, [number, number][]> = {
        across: [
          [1, 0],
          [30, 0],
          [30, 30],
        ],
        along: [
          [0, 1],
          [0, 30],
          [30, 30],
        ],
        both: [
          [2, 2],
          [40, 40],
        ],
        back: [
          [0, -1],
          [-30, -30],
        ],
        backAcross: [
          [-1, 0],
          [-30, 0],
        ],
      }
      for (const [name, places] of Object.entries(moves)) {
        clock.time += 2000
        seen[`${direction} ${name}`] = press(drawer, drawer.content!, places)
        await settled()
        drawer.finishAnimations()
      }
    }
    await the(seen).should.deep.equal(MOVED)
  })

  test('what a drag starts on, and what happened before, may stop it', async function () {
    const seen: Record<string, string> = {}
    for (const direction of ['bottom', 'top', 'right'] as const) {
      await render(<template><Inside @direction={{direction}} /></template>)
      const drawer = new DrawerHarness()
      await drawer.open()
      drawer.finishAnimations()
      const sign = direction === 'top' ? -1 : 1
      const go = async (name: string, selector: string) => {
        const from = document.querySelector(selector)!
        const at = (moved: number): [number, number] =>
          direction === 'right' ? [moved, 0] : [0, moved * sign]
        seen[`${direction} ${name}`] = press(drawer, from, [at(20), at(40)])
        await settled()
        drawer.finishAnimations()
        clock.time += 100
      }
      const title = '[data-test-title]'
      const scroller = document.querySelector('[data-test-scroller]')!
      await go('just opened', title)
      clock.time += 2000
      await go('select', '[data-test-select]')
      await go('title', title)
      getSelection()!.selectAllChildren(scroller)
      await go('selected text', title)
      getSelection()!.removeAllRanges()
      scroller.scrollTop = 50
      await go('scrolled', '[data-test-scroller]')
      scroller.scrollTop = 0
      await go('scrolled a moment ago', '[data-test-scroller]')
      clock.time += 2000
      await go('scrolled long ago', '[data-test-scroller]')
    }
    await the(seen).should.deep.equal(STARTED)
  })

  test('the keyboard of a phone resizes it, or moves it up', async function () {
    const viewport = window.visualViewport!
    const seen: Record<string, string[]> = {}
    const cases: Record<string, [height: string, fixed: boolean, snapPoints?: SnapPoint[]]> = {
      short: ['30vh', false],
      tall: ['90vh', false],
      'short, fixed': ['30vh', true],
      'tall, fixed': ['90vh', true],
      snap: ['100vh', false, [0.5, 1]],
    }
    const full = window.innerHeight
    try {
      for (const [name, [height, fixed, snapPoints]] of Object.entries(cases)) {
        const style = `inset: auto 0 0 0; height: ${height}`
        await render(
          <template>
            <PanelStyles />
            <Drawer
              @defaultOpen={{true}}
              @fixed={{fixed}}
              @snapPoints={{snapPoints}}
              @defaultActiveSnapPoint={{1}}
              as |d|
            >
              <d.Content class="drag-panel" {{styled style}}>
                <d.Title>Keyboard</d.Title>
                <input aria-label="Name" data-test-name />
              </d.Content>
            </Drawer>
          </template>,
        )
        const drawer = new DrawerHarness()
        // A frame after it renders, it slides to its first snap point.
        if (snapPoints) {
          await waitUntil(
            () => drawer.content!.getAttribute('data-vaul-delayed-snap-points') === 'true',
          )
        }
        drawer.finishAnimations()
        const field = document.querySelector<HTMLElement>('[data-test-name]')!
        seen[name] = []
        const resize = (part: number) => {
          Object.defineProperty(viewport, 'height', { configurable: true, value: full * part })
          viewport.dispatchEvent(new Event('resize'))
          drawer.finishAnimations()
          const { height: h, bottom } = drawer.content!.style
          const of = (value: string) =>
            value.endsWith('px') ? (parseFloat(value) / full).toFixed(2) : 'own'
          seen[name]!.push(`${part}: height ${of(h)} bottom ${of(bottom)}`)
        }
        resize(0.6)
        field.focus()
        for (const part of [1, 0.6, 0.55, 0.2, 1]) resize(part)
      }
    } finally {
      delete (viewport as { height?: number }).height
    }
    await the(seen).should.deep.equal(KEYBOARD)
  })
})
