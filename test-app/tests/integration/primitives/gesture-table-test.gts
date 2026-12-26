import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { SCROLL_LOCKED, lockScroll } from '@ember-joinery/primitives/scroll-lock'
import {
  Toaster,
  toast,
  type SwipeDirection,
  type ToastPosition,
} from '@ember-joinery/primitives/toast'
import { the } from '@ember-joinery/test-support'

// What a finger, a mouse or a wheel does, for each direction, on a toast and on a locked page.

type Move = [x: number, y: number]

/** What each swipe of a toast did: how far it went, then whether it went out, and where. */
const SWIPED: Record<string, string> = {
  'bottom right, far left': '0,0 -10,0 -13,0 back',
  'bottom right, short and slow left': '-8,0 back',
  'bottom right, short and fast left': '-8,0 out left',
  'bottom right, far right': '0,0 30,0 60,0 out right',
  'bottom right, short and slow right': '20,0 back',
  'bottom right, short and fast right': '20,0 out right',
  'bottom right, far up': '0,0 0,-10 0,-13 back',
  'bottom right, short and slow up': '0,-8 back',
  'bottom right, short and fast up': '0,-8 out up',
  'bottom right, far down': '0,0 0,30 0,60 out down',
  'bottom right, short and slow down': '0,20 back',
  'bottom right, short and fast down': '0,20 out down',
  'top left, far left': '0,0 -30,0 -60,0 out left',
  'top left, short and slow left': '-20,0 back',
  'top left, short and fast left': '-20,0 out left',
  'top left, far right': '0,0 10,0 13,0 back',
  'top left, short and slow right': '8,0 back',
  'top left, short and fast right': '8,0 out right',
  'top left, far up': '0,0 0,-30 0,-60 out up',
  'top left, short and slow up': '0,-20 back',
  'top left, short and fast up': '0,-20 out up',
  'top left, far down': '0,0 0,10 0,13 back',
  'top left, short and slow down': '0,8 back',
  'top left, short and fast down': '0,8 out down',
  'top center, far left': '0,0 0,0 0,0 back',
  'top center, short and slow left': '0,0 back',
  'top center, short and fast left': '0,0 back',
  'top center, far right': '0,0 0,0 0,0 back',
  'top center, short and slow right': '0,0 back',
  'top center, short and fast right': '0,0 back',
  'top center, far up': '0,0 0,-30 0,-60 out up',
  'top center, short and slow up': '0,-20 back',
  'top center, short and fast up': '0,-20 out up',
  'top center, far down': '0,0 0,10 0,13 back',
  'top center, short and slow down': '0,8 back',
  'top center, short and fast down': '0,8 out down',
  'every way, far left': '0,0 -30,0 -60,0 out left',
  'every way, short and slow left': '-20,0 back',
  'every way, short and fast left': '-20,0 out left',
  'every way, far right': '0,0 30,0 60,0 out right',
  'every way, short and slow right': '20,0 back',
  'every way, short and fast right': '20,0 out right',
  'every way, far up': '0,0 0,-30 0,-60 out up',
  'every way, short and slow up': '0,-20 back',
  'every way, short and fast up': '0,-20 out up',
  'every way, far down': '0,0 0,30 0,60 out down',
  'every way, short and slow down': '0,20 back',
  'every way, short and fast down': '0,20 out down',
  'only left, far left': '0,0 -30,0 -60,0 out left',
  'only left, short and slow left': '-20,0 back',
  'only left, short and fast left': '-20,0 out left',
  'only left, far right': '0,0 10,0 13,0 back',
  'only left, short and slow right': '8,0 back',
  'only left, short and fast right': '8,0 out right',
  'only left, far up': '0,0 0,0 0,0 back',
  'only left, short and slow up': '0,0 back',
  'only left, short and fast up': '0,0 back',
  'only left, far down': '0,0 0,0 0,0 back',
  'only left, short and slow down': '0,0 back',
  'only left, short and fast down': '0,0 back',
  'no way, far left': '0,0 0,0 0,0 back',
  'no way, short and slow left': '0,0 back',
  'no way, short and fast left': '0,0 back',
  'no way, far right': '0,0 0,0 0,0 back',
  'no way, short and slow right': '0,0 back',
  'no way, short and fast right': '0,0 back',
  'no way, far up': '0,0 0,0 0,0 back',
  'no way, short and slow up': '0,0 back',
  'no way, short and fast up': '0,0 back',
  'no way, far down': '0,0 0,0 0,0 back',
  'no way, short and slow down': '0,0 back',
  'no way, short and fast down': '0,0 back',
  'there and back': '30,0 -10,0 back',
  across: '30,0 5,0 back',
  'a click': '0,0 back',
}

/** Whether a locked page cancels each wheel and each touch move. */
const LOCKED: Record<string, string> = {
  'page at the start': 'xxxxxx xxxxxx xxx xxx',
  'page at the middle': 'xxxxxx xxxxxx xxx xxx',
  'page at the end': 'xxxxxx xxxxxx xxx xxx',
  'panel at the start': '-x-x-x x-x-xx xx- xx-',
  'panel at the middle': '------ ------ --- ---',
  'panel at the end': 'x-x-x- -x-x-- --x --x',
  'long at the start': '-x-x-x x-x-xx xx- xx-',
  'long at the middle': '------ ------ --- ---',
  'long at the end': 'x-x-x- -x-x-- --x --x',
  'rtl at the start': 'xxx-xx xx-xxx xxx --x',
  'rtl at the middle': 'xx--xx xx--xx xxx ---',
  'rtl at the end': 'xx-xxx xxx-xx xxx xx-',
  'short at the start': 'xxxxxx xxxxxx xxx xxx',
  'short at the middle': 'xxxxxx xxxxxx xxx xxx',
  'short at the end': 'xxxxxx xxxxxx xxx xxx',
  'range at the start': '-x-x-x x---xx x-- -xx',
  'range at the middle': '------ ------ --- ---',
  'range at the end': 'x-x-x- -x---- --- ---',
  'two fingers': '--',
  'a pinch of the wheel': '--',
  'no pinch': 'xxx',
  'selected text': '------ x-xxxx x',
  'a caret': 'x-xxxx',
}

module('Integration | primitives | gestures, each direction', function (hooks) {
  setupRenderingTest(hooks)

  test('a swipe of a toast', async function () {
    const seen: Record<string, string> = {}
    const realNow = Date.now
    let now = realNow.call(Date)
    Date.now = () => now
    const swipe = async (
      position: ToastPosition,
      directions: SwipeDirection[] | undefined,
      moves: Move[],
      ms: number,
    ) => {
      await render(
        <template><Toaster @position={{position}} @swipeDirections={{directions}} /></template>,
      )
      const dismissed: unknown[] = []
      toast('Swipe me', { onDismiss: t => dismissed.push(t.title) })
      await settled()
      const item = document.querySelector<HTMLElement>('[data-sonner-toast]')!
      const send = (type: string, [x, y]: Move) =>
        item.dispatchEvent(
          new PointerEvent(type, { bubbles: true, clientX: 500 + x, clientY: 500 + y }),
        )
      const went: string[] = []
      send('pointerdown', [0, 0])
      for (const move of moves) {
        send('pointermove', move)
        await settled()
        const amount = (axis: string) =>
          Math.round(parseFloat(item.style.getPropertyValue(`--swipe-amount-${axis}`)))
        went.push(`${amount('x')},${amount('y')}`)
      }
      now += ms
      send('pointerup', moves.at(-1)!)
      await rerender()
      went.push(dismissed.length ? 'out' : 'back')
      now += 1000
      const direction = item.dataset['swipeDirection']
      if (direction) went.push(direction)
      toast.dismiss()
      await settled()
      return went.join(' ')
    }
    const all: SwipeDirection[] = ['top', 'right', 'bottom', 'left']
    try {
      for (const [name, position, directions] of [
        ['bottom right', 'bottom-right', undefined],
        ['top left', 'top-left', undefined],
        ['top center', 'top-center', undefined],
        ['every way', 'bottom-right', all],
        ['only left', 'bottom-right', ['left']],
        ['no way', 'bottom-right', []],
      ] as [string, ToastPosition, SwipeDirection[] | undefined][]) {
        for (const [way, x, y] of [
          ['left', -1, 0],
          ['right', 1, 0],
          ['up', 0, -1],
          ['down', 0, 1],
        ] as [string, number, number][]) {
          const far: Move[] = [
            [x, y],
            [x * 30, y * 30],
            [x * 60, y * 60],
          ]
          seen[`${name}, far ${way}`] = await swipe(position, directions, far, 5000)
          const short: Move[] = [[x * 20 + y * 5, y * 20 + x * 5]]
          seen[`${name}, short and slow ${way}`] = await swipe(position, directions, short, 1000)
          seen[`${name}, short and fast ${way}`] = await swipe(position, directions, short, 50)
        }
      }
      seen['there and back'] = await swipe(
        'bottom-right',
        undefined,
        [
          [30, 5],
          [-30, 5],
        ],
        1000,
      )
      seen['across'] = await swipe(
        'bottom-right',
        undefined,
        [
          [30, 5],
          [5, 90],
        ],
        1000,
      )
      seen['a click'] = await swipe('bottom-right', undefined, [[1, 1]], 10)
    } finally {
      Date.now = realNow
    }
    await the(seen).should.deep.equal(SWIPED)
  })

  test('a wheel and a finger on a locked page', async function () {
    const seen: Record<string, string> = {}
    document.getSelection()?.removeAllRanges()
    await render(
      <template>
        <p data-test-page>Page</p>
        <div data-test-panel style="width: 100px; height: 50px; overflow: auto">
          <div style="width: 500px; height: 500px" data-test-long>
            Long
            <input type="range" aria-label="Size" data-test-range />
          </div>
        </div>
        <div dir="rtl" data-test-rtl style="width: 100px; height: 50px; overflow: auto">
          <div style="width: 500px; height: 20px">Wide</div>
        </div>
        <div data-test-short style="height: 50px; overflow: auto">Short</div>
      </template>,
    )
    const find = (id: string) => document.querySelector<HTMLElement>(`[data-test-${id}]`)!
    const wheel = (target: Element, [deltaX, deltaY]: Move, ctrlKey = false) => {
      const init = { deltaX, deltaY, ctrlKey, bubbles: true, cancelable: true }
      const event = new WheelEvent('wheel', init)
      target.dispatchEvent(event)
      return event.defaultPrevented ? 'x' : '-'
    }
    const touch = (target: Element, type: string, [x, y]: Move, fingers = 1) => {
      const touches = Array.from(
        { length: fingers },
        (_, identifier) => new Touch({ identifier, target, clientX: 100 + x, clientY: 100 + y }),
      )
      const init = { touches, changedTouches: touches, bubbles: true, cancelable: true }
      const event = new TouchEvent(type, init)
      target.dispatchEvent(event)
      return event.defaultPrevented ? 'x' : '-'
    }
    const drag = (target: Element, moves: Move[]) => {
      touch(target, 'touchstart', [0, 0])
      return moves.map(move => touch(target, 'touchmove', move)).join('')
    }
    const ways: Move[] = [
      [0, 10],
      [0, -10],
      [10, 0],
      [-10, 0],
      [10, 10],
      [0, 0],
    ]
    const inside = ['panel', 'rtl', 'short'].map(find)
    const lock = lockScroll(document, { inside })
    try {
      for (const id of ['page', 'panel', 'long', 'rtl', 'short', 'range']) {
        const target = find(id)
        for (const [at, left, top] of [
          ['start', 0, 0],
          ['middle', 100, 100],
          ['end', 1000, 1000],
        ] as [string, number, number][]) {
          for (const shard of inside) shard.scrollTo(shard.dir === 'rtl' ? -left : left, top)
          const wheels = ways.map(way => wheel(target, way)).join('')
          const drags = ways.map(way => drag(target, [way])).join('')
          const turns = drag(target, [
            [0, 5],
            [20, 5],
            [20, -5],
          ])
          const sideways = drag(target, [
            [5, 0],
            [5, 20],
            [-5, 20],
          ])
          seen[`${id} at the ${at}`] = `${wheels} ${drags} ${turns} ${sideways}`
        }
      }
      const panel = find('panel')
      panel.scrollTo(100, 100)
      seen['two fingers'] =
        touch(panel, 'touchmove', [0, 9], 2) + touch(panel, 'touchmove', [0, 9], 3)
      seen['a pinch of the wheel'] = wheel(find('page'), [0, 9], true) + wheel(panel, [0, 9], true)
      lock.update({ inside, allowPinchZoom: false })
      seen['no pinch'] =
        wheel(find('page'), [0, 9], true) +
        wheel(panel, [0, 9], true) +
        touch(panel, 'touchmove', [0, 9], 2)
      document.getSelection()!.selectAllChildren(find('long'))
      panel.scrollTo(0, 0)
      seen['selected text'] =
        `${drag(find('long'), ways)} ${drag(panel, ways)} ${wheel(panel, [0, -9])}`
      document.getSelection()!.collapse(find('long'), 0)
      seen['a caret'] = drag(find('long'), ways)
    } finally {
      lock.release()
      document.getSelection()!.removeAllRanges()
    }
    await the(document.body.hasAttribute(SCROLL_LOCKED)).should.be.false()
    await the(seen).should.deep.equal(LOCKED)
  })
})
