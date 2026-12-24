import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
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
    send('pointerup', moves.at(-1)!)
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

  test('a drag that closes a drawer with snap points tells @onRelease that it closed', async function () {
    const options = { snapPoints: [0.25, 1] }
    const swiped = await drag({ ...options, active: 0.25 }, [0.1], 100)
    await the(swiped.at(-1)).should.equal('released false closed')
    const flung = await drag({ ...options, active: 1 }, [0.1], 10)
    await the(flung.at(-1)).should.equal('released false closed')
  })
})
