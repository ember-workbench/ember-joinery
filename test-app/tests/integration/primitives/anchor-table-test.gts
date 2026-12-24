import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import {
  ANCHOR_PROPERTIES,
  anchor,
  type AnchorData,
  type AnchorOptions,
} from '@ember-joinery/primitives/anchor'
import { the } from '@ember-joinery/test-support'

// Where each set of options places an element, and what it sets on it, in both modes.

/** Where the 60 by 20 anchor is. */
const PLACES = {
  middle: 'position: fixed; left: 400px; top: 300px',
  topLeft: 'position: fixed; left: 5px; top: 5px',
  bottomRight: 'position: fixed; right: 5px; bottom: 5px',
  absolute: 'position: absolute; left: 400px; top: 300px',
}

interface Case extends Omit<AnchorOptions, 'arrow' | 'setData'> {
  at?: keyof typeof PLACES
  rtl?: boolean
  arrow?: boolean
}

/** Whole numbers, with those that count from the far edge of the window as `W-10` or `H-10`. */
function readable(value: number, size: number, name: string): string {
  return value > size / 2 ? `${name}-${Math.round(size - value)}` : String(Math.round(value))
}

const wide = (value: number) => readable(value, document.documentElement.clientWidth, 'W')
const tall = (value: number) => readable(value, document.documentElement.clientHeight, 'H')

async function place({ at = 'middle', rtl, arrow, ...options }: Case): Promise<string[]> {
  const stage = document.createElement('div')
  stage.dir = rtl ? 'rtl' : 'ltr'
  stage.style.cssText = 'position: fixed; inset: 0; font: 10px/1 monospace'
  stage.innerHTML = `
    <div style="width: 60px; height: 20px; ${PLACES[at]}"></div>
    <div style="width: 100px; height: 40px"><i style="display: block; width: 10px; height: 6px"></i></div>`
  document.body.append(stage)
  const [reference, floating] = stage.children as unknown as [HTMLElement, HTMLElement]
  const tip = floating.querySelector<HTMLElement>('i')!
  const state = () => stage.innerHTML.replaceAll(/;\s*"/g, '"')
  const before = state()
  let data: AnchorData | undefined
  const stop = anchor(floating, reference, {
    ...options,
    arrow: arrow ? tip : undefined,
    setData: next => (data = next),
  })
  try {
    await settled()
    const rect = floating.getBoundingClientRect()
    const style = (name: string) => floating.style.getPropertyValue(name)
    const px = (name: string) => parseFloat(style(name))
    const seen = [
      `${floating.dataset['side']} ${floating.dataset['align']} at ${wide(rect.left)}, ${tall(rect.top)}`,
      `room ${wide(px(ANCHOR_PROPERTIES.availableWidth))}, ${tall(px(ANCHOR_PROPERTIES.availableHeight))}`,
      `from ${style(ANCHOR_PROPERTIES.transformOrigin)}`,
      `data ${data!.mode} ${data!.initialPlacement} ${data!.placement} ${data!.strategy} ${wide(data!.x)}, ${tall(data!.y)}`,
    ]
    if (arrow) {
      const { x, y, centerOffset } = data!.middlewareData.arrow ?? {}
      seen.push(`arrow ${x} ${y} ${centerOffset}`, tip.style.cssText)
    }
    const margins = ['top', 'right', 'bottom', 'left'].map(side => style(`margin-${side}`))
    seen.push(`margins ${margins.join(' ')} ${style('visibility')}`)
    return seen
  } finally {
    stop()
    if (state() !== before) throw new Error(`not put back: ${state()}`)
    stage.remove()
  }
}

module('Integration | primitives | anchor | each option', function (hooks) {
  setupRenderingTest(hooks)

  let forced: boolean | undefined
  hooks.beforeEach(function () {
    forced = globalThis.JOINERY_ANCHOR_FALLBACK
  })
  hooks.afterEach(function () {
    globalThis.JOINERY_ANCHOR_FALLBACK = forced
  })

  test('an offset along the side does not change the edge that it says it lines up with', async function () {
    for (const fallback of [false, true]) {
      globalThis.JOINERY_ANCHOR_FALLBACK = fallback
      const end = await place({ side: 'left', align: 'end', alignOffset: -11 })
      await the(end[0]).should.equal('left end at 300, 291')
      await the(end[2]).should.equal('from 100px 100%')
      const start = await place({ side: 'bottom', align: 'start', alignOffset: -21, rtl: true })
      await the(start[0]).should.equal('bottom start at 381, 320')
      const flipped = { side: 'top', align: 'end', at: 'topLeft', alignOffset: -21 } as const
      // Only Floating UI also shifts it into view.
      await the((await place(flipped))[0]).should.match(/^bottom start at /)
    }
  })
})
