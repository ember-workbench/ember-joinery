import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import {
  ANCHOR_PROPERTIES,
  anchor,
  supportsAnchorPositioning,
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
      seen.push(
        `arrow ${x} ${y} ${centerOffset}`,
        tip.style.cssText.replace(/;$/, '').split('; ').sort().join('; '),
      )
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

const CASES: Record<string, Case> = {
  nothing: {},
  'bottom start': { side: 'bottom', align: 'start', sideOffset: 4, alignOffset: 3 },
  'bottom end': { side: 'bottom', align: 'end', sideOffset: 4, alignOffset: 3 },
  'bottom start, right to left': { side: 'bottom', align: 'start', alignOffset: 3, rtl: true },
  'top end, right to left': { side: 'top', align: 'end', alignOffset: 3, rtl: true },
  'right start': { side: 'right', align: 'start', sideOffset: 4, alignOffset: 3 },
  'right end, right to left': { side: 'right', align: 'end', alignOffset: 3, rtl: true },
  'left center': { side: 'left', sideOffset: 7 },
  'top, in the corner, flips': { side: 'top', align: 'end', at: 'topLeft' },
  'left, in the corner, flips': { side: 'left', align: 'start', at: 'topLeft', sideOffset: 2 },
  'bottom, in the far corner, flips': { side: 'bottom', align: 'start', at: 'bottomRight' },
  'right, in the far corner, flips': { side: 'right', align: 'start', at: 'bottomRight' },
  'in the corner, no collisions': { side: 'left', at: 'topLeft', avoidCollisions: false },
  'a placement': { placement: 'right-end' },
  'a placement and a side': { placement: 'right-end', side: 'top' },
  'an offset': { placement: 'top-start', offsetOptions: 9 },
  'offset axes': { placement: 'top-end', offsetOptions: { mainAxis: 9, alignmentAxis: 5 } },
  'a cross axis': { placement: 'bottom', offsetOptions: { crossAxis: 11 }, sideOffset: 2 },
  'a cross axis, aligned': { placement: 'left-end', offsetOptions: { crossAxis: 11 } },
  'an arrow below': { side: 'bottom', arrow: true, sideOffset: 2 },
  'an arrow above': { side: 'top', align: 'start', arrow: true },
  'an arrow to the right': { side: 'right', align: 'end', arrow: true, arrowPadding: 20 },
  'an arrow to the left': { side: 'left', arrow: true, alignOffset: 8 },
  'an arrow kept off a corner': { side: 'bottom', align: 'end', arrow: true, arrowPadding: 40 },
  'a padding': { side: 'left', at: 'topLeft', collisionPadding: 12 },
  'a padding for each side': { at: 'bottomRight', collisionPadding: { right: 30, bottom: 3 } },
  'partly sticky': { side: 'bottom', at: 'topLeft', sticky: 'partial', collisionPadding: 90 },
  'flips only the side': {
    side: 'top',
    align: 'end',
    at: 'topLeft',
    flipOptions: { crossAxis: false },
  },
  'flips no side': { side: 'top', align: 'end', at: 'topLeft', flipOptions: { mainAxis: false } },
  'keeps its alignment': {
    side: 'top',
    align: 'end',
    at: 'topLeft',
    flipOptions: { flipAlignment: false },
  },
  absolute: { strategy: 'absolute', at: 'absolute', hideWhenDetached: false },
}

/** What each case gives with CSS anchor positioning, where it can be used, or Floating UI. */
const PLACED: Record<string, string[]> = {
  nothing: [
    'bottom center at 380, 320',
    'room W-0, H-320',
    'from 50% 0px',
    'data css bottom bottom fixed 380, 320',
    'margins 0px 0px 0px 0px ',
  ],
  'bottom start': [
    'bottom start at 403, 324',
    'room W-0, H-324',
    'from 0% 0px',
    'data css bottom-start bottom-start fixed 403, 324',
    'margins 4px 0px 0px 3px ',
  ],
  'bottom end': [
    'bottom end at 357, 324',
    'room W-0, H-324',
    'from 100% 0px',
    'data css bottom-end bottom-end fixed 357, 324',
    'margins 4px 3px 0px 0px ',
  ],
  'bottom start, right to left': [
    'bottom start at 357, 320',
    'room W-0, H-320',
    'from 0% 0px',
    'data css bottom-start bottom-start fixed 357, 320',
    'margins 0px 3px 0px 0px ',
  ],
  'top end, right to left': [
    'top end at 403, 260',
    'room W-0, 300',
    'from 100% 40px',
    'data css top-end top-end fixed 403, 260',
    'margins 0px 0px 0px 3px ',
  ],
  'right start': [
    'right start at 464, 303',
    'room W-464, H-0',
    'from 0px 0%',
    'data css right-start right-start fixed 464, 303',
    'margins 3px 0px 0px 4px ',
  ],
  'right end, right to left': [
    'right end at 460, 277',
    'room W-460, H-0',
    'from 0px 100%',
    'data css right-end right-end fixed 460, 277',
    'margins 0px 0px 3px 0px ',
  ],
  'left center': [
    'left center at 293, 290',
    'room 393, H-0',
    'from 100px 50%',
    'data css left left fixed 293, 290',
    'margins 0px 7px 0px 0px ',
  ],
  'top, in the corner, flips': [
    'bottom start at 5, 25',
    'room W-0, H-25',
    'from 0% 0px',
    'data css top-end bottom-start fixed 5, 25',
    'margins 0px 0px 0px 0px ',
  ],
  'left, in the corner, flips': [
    'right start at 67, 5',
    'room W-67, H-0',
    'from 0px 0%',
    'data css left-start right-start fixed 67, 5',
    'margins 0px 2px 0px 0px ',
  ],
  'bottom, in the far corner, flips': [
    'top end at W-105, H-65',
    'room W-0, H-25',
    'from 100% 40px',
    'data css bottom-start top-end fixed W-105, H-65',
    'margins 0px 0px 0px 0px ',
  ],
  'right, in the far corner, flips': [
    'left end at W-165, H-45',
    'room W-65, H-0',
    'from 100px 100%',
    'data css right-start left-end fixed W-165, H-45',
    'margins 0px 0px 0px 0px ',
  ],
  'in the corner, no collisions': [
    'right center at 0, 0',
    'room W-65, H-0',
    'from 0px 50%',
    'data css left right fixed 0, 0',
    'margins 0px 0px 0px 0px ',
  ],
  'a placement': [
    'right end at 460, 280',
    'room W-460, H-0',
    'from 0px 100%',
    'data css right-end right-end fixed 460, 280',
    'margins 0px 0px 0px 0px ',
  ],
  'a placement and a side': [
    'top end at 360, 260',
    'room W-0, 300',
    'from 100% 40px',
    'data css top-end top-end fixed 360, 260',
    'margins 0px 0px 0px 0px ',
  ],
  'an offset': [
    'top start at 400, 251',
    'room W-0, 291',
    'from 0% 40px',
    'data css top-start top-start fixed 400, 251',
    'margins 0px 0px 9px 0px ',
  ],
  'offset axes': [
    'top end at 355, 251',
    'room W-0, 291',
    'from 100% 40px',
    'data css top-end top-end fixed 355, 251',
    'margins 0px 5px 9px 0px ',
  ],
  'a cross axis': [
    'bottom center at 391, 322',
    'room W-0, H-322',
    'from 50% 0px',
    'data floating-ui bottom bottom fixed 391, 322',
    'margins 0px 0px 0px 0px ',
  ],
  'a cross axis, aligned': [
    'left end at 300, 291',
    'room 400, H-0',
    'from 100px 100%',
    'data css left-end left-end fixed 300, 291',
    'margins 0px 0px -11px 0px ',
  ],
  'an arrow below': [
    'bottom center at 380, 328',
    'room W-0, H-328',
    'from 50px -6px',
    'data css bottom bottom fixed 380, 328',
    'arrow 45 undefined 0',
    'display: block; height: 6px; left: 45px; position: absolute; top: 0px; transform-origin: center 0px; transform: rotate(180deg); width: 10px',
    'margins 8px 0px 0px 0px ',
  ],
  'an arrow above': [
    'top start at 400, 254',
    'room W-0, 294',
    'from 30px 46px',
    'data css top-start top-start fixed 400, 254',
    'arrow 25 undefined 0',
    'bottom: 0px; display: block; height: 6px; left: 25px; position: absolute; transform: translateY(100%); width: 10px',
    'margins 0px 0px 6px 0px ',
  ],
  'an arrow to the right': [
    'right end at 466, 280',
    'room W-466, H-0',
    'from 0px 100%',
    'data css right-end right-end fixed 466, 280',
    'arrow undefined 20 7',
    'display: block; height: 6px; left: 0px; position: absolute; top: 20px; transform-origin: 0px 0px; transform: translateY(50%) rotate(90deg) translateX(-50%); visibility: hidden; width: 10px',
    'margins 0px 0px 0px 6px ',
  ],
  'an arrow to the left': [
    'left center at 294, 290',
    'room 394, H-0',
    'from 106px 20px',
    'data css left left fixed 294, 290',
    'arrow undefined 17 0',
    'display: block; height: 6px; position: absolute; right: 0px; top: 17px; transform-origin: 100% 0px; transform: translateY(50%) rotate(-90deg) translateX(50%); width: 10px',
    'margins 0px 6px 0px 0px ',
  ],
  'an arrow kept off a corner': [
    'bottom end at 360, 326',
    'room W-0, H-326',
    'from 100% 0px',
    'data css bottom-end bottom-end fixed 360, 326',
    'arrow 50 undefined 15',
    'display: block; height: 6px; left: 50px; position: absolute; top: 0px; transform-origin: center 0px; transform: rotate(180deg); visibility: hidden; width: 10px',
    'margins 6px 0px 0px 0px ',
  ],
  'a padding': [
    'right center at 65, 12',
    'room W-77, H-24',
    'from 0px 50%',
    'data floating-ui left right fixed 65, 12',
    'margins 0px 0px 0px 0px ',
  ],
  'a padding for each side': [
    'top center at W-130, H-65',
    'room W-30, H-25',
    'from 50% 40px',
    'data floating-ui bottom top fixed W-130, H-65',
    'margins 0px 0px 0px 0px ',
  ],
  'partly sticky': [
    'bottom center at 65, 25',
    'room W-180, H-180',
    'from 50% 0px',
    'data floating-ui bottom bottom fixed 65, 25',
    'margins 0px 0px 0px 0px hidden',
  ],
  'flips only the side': [
    'bottom start at 0, 0',
    'room W-0, H-25',
    'from 0% 0px',
    'data css top-end bottom-start fixed 0, 0',
    'margins 0px 0px 0px 0px ',
  ],
  'flips no side': [
    'bottom start at 0, 0',
    'room W-0, H-25',
    'from 0% 0px',
    'data css top-end bottom-start fixed 0, 0',
    'margins 0px 0px 0px 0px ',
  ],
  'keeps its alignment': [
    'bottom start at 0, 0',
    'room W-0, H-25',
    'from 0% 0px',
    'data css top-end bottom-start fixed 0, 0',
    'margins 0px 0px 0px 0px ',
  ],
  absolute: [
    'bottom center at 380, 320',
    'room W-0, H-320',
    'from 50% 0px',
    'data css bottom bottom absolute 380, 320',
    'margins 0px 0px 0px 0px ',
  ],
}

/** What each case gives with Floating UI. */
const FALLBACK: Record<string, string[]> = {
  nothing: [
    'bottom center at 380, 320',
    'room W-0, H-320',
    'from 50% 0px',
    'data floating-ui bottom bottom fixed 380, 320',
    'margins 0px 0px 0px 0px ',
  ],
  'bottom start': [
    'bottom start at 403, 324',
    'room W-0, H-324',
    'from 0% 0px',
    'data floating-ui bottom-start bottom-start fixed 403, 324',
    'margins 0px 0px 0px 0px ',
  ],
  'bottom end': [
    'bottom end at 357, 324',
    'room W-0, H-324',
    'from 100% 0px',
    'data floating-ui bottom-end bottom-end fixed 357, 324',
    'margins 0px 0px 0px 0px ',
  ],
  'bottom start, right to left': [
    'bottom start at 357, 320',
    'room W-0, H-320',
    'from 0% 0px',
    'data floating-ui bottom-start bottom-start fixed 357, 320',
    'margins 0px 0px 0px 0px ',
  ],
  'top end, right to left': [
    'top end at 403, 260',
    'room W-0, 300',
    'from 100% 40px',
    'data floating-ui top-end top-end fixed 403, 260',
    'margins 0px 0px 0px 0px ',
  ],
  'right start': [
    'right start at 464, 303',
    'room W-464, H-0',
    'from 0px 0%',
    'data floating-ui right-start right-start fixed 464, 303',
    'margins 0px 0px 0px 0px ',
  ],
  'right end, right to left': [
    'right end at 460, 277',
    'room W-460, H-0',
    'from 0px 100%',
    'data floating-ui right-end right-end fixed 460, 277',
    'margins 0px 0px 0px 0px ',
  ],
  'left center': [
    'left center at 293, 290',
    'room 393, H-0',
    'from 100px 50%',
    'data floating-ui left left fixed 293, 290',
    'margins 0px 0px 0px 0px ',
  ],
  'top, in the corner, flips': [
    'bottom start at 5, 25',
    'room W-0, H-25',
    'from 0% 0px',
    'data floating-ui top-end bottom-start fixed 5, 25',
    'margins 0px 0px 0px 0px ',
  ],
  'left, in the corner, flips': [
    'right start at 67, 5',
    'room W-67, H-0',
    'from 0px 0%',
    'data floating-ui left-start right-start fixed 67, 5',
    'margins 0px 0px 0px 0px ',
  ],
  'bottom, in the far corner, flips': [
    'top end at W-105, H-65',
    'room W-0, H-25',
    'from 100% 40px',
    'data floating-ui bottom-start top-end fixed W-105, H-65',
    'margins 0px 0px 0px 0px ',
  ],
  'right, in the far corner, flips': [
    'left end at W-165, H-45',
    'room W-65, H-0',
    'from 100px 100%',
    'data floating-ui right-start left-end fixed W-165, H-45',
    'margins 0px 0px 0px 0px ',
  ],
  'in the corner, no collisions': [
    'left center at -95, -5',
    'room 5, 30',
    'from 100px 50%',
    'data floating-ui left left fixed -95, -5',
    'margins 0px 0px 0px 0px ',
  ],
  'a placement': [
    'right end at 460, 280',
    'room W-460, H-0',
    'from 0px 100%',
    'data floating-ui right-end right-end fixed 460, 280',
    'margins 0px 0px 0px 0px ',
  ],
  'a placement and a side': [
    'top end at 360, 260',
    'room W-0, 300',
    'from 100% 40px',
    'data floating-ui top-end top-end fixed 360, 260',
    'margins 0px 0px 0px 0px ',
  ],
  'an offset': [
    'top start at 400, 251',
    'room W-0, 291',
    'from 0% 40px',
    'data floating-ui top-start top-start fixed 400, 251',
    'margins 0px 0px 0px 0px ',
  ],
  'offset axes': [
    'top end at 355, 251',
    'room W-0, 291',
    'from 100% 40px',
    'data floating-ui top-end top-end fixed 355, 251',
    'margins 0px 0px 0px 0px ',
  ],
  'a cross axis': [
    'bottom center at 391, 322',
    'room W-0, H-322',
    'from 50% 0px',
    'data floating-ui bottom bottom fixed 391, 322',
    'margins 0px 0px 0px 0px ',
  ],
  'a cross axis, aligned': [
    'left end at 300, 291',
    'room 400, H-0',
    'from 100px 100%',
    'data floating-ui left-end left-end fixed 300, 291',
    'margins 0px 0px 0px 0px ',
  ],
  'an arrow below': [
    'bottom center at 380, 328',
    'room W-0, H-328',
    'from 50px -6px',
    'data floating-ui bottom bottom fixed 380, 328',
    'arrow 45 undefined 0',
    'display: block; height: 6px; left: 45px; position: absolute; top: 0px; transform-origin: center 0px; transform: rotate(180deg); width: 10px',
    'margins 0px 0px 0px 0px ',
  ],
  'an arrow above': [
    'top start at 400, 254',
    'room W-0, 294',
    'from 30px 46px',
    'data floating-ui top-start top-start fixed 400, 254',
    'arrow 25 undefined 0',
    'bottom: 0px; display: block; height: 6px; left: 25px; position: absolute; transform: translateY(100%); width: 10px',
    'margins 0px 0px 0px 0px ',
  ],
  'an arrow to the right': [
    'right end at 466, 289',
    'room W-466, H-0',
    'from -6px 21px',
    'data floating-ui right-end right-end fixed 466, 289',
    'arrow undefined 18 0',
    'display: block; height: 6px; left: 0px; position: absolute; top: 18px; transform-origin: 0px 0px; transform: translateY(50%) rotate(90deg) translateX(-50%); width: 10px',
    'margins 0px 0px 0px 0px ',
  ],
  'an arrow to the left': [
    'left center at 294, 290',
    'room 394, H-0',
    'from 106px 20px',
    'data floating-ui left left fixed 294, 290',
    'arrow undefined 17 0',
    'display: block; height: 6px; position: absolute; right: 0px; top: 17px; transform-origin: 100% 0px; transform: translateY(50%) rotate(-90deg) translateX(50%); width: 10px',
    'margins 0px 0px 0px 0px ',
  ],
  'an arrow kept off a corner': [
    'bottom end at 375, 326',
    'room W-0, H-326',
    'from 55px -6px',
    'data floating-ui bottom-end bottom-end fixed 375, 326',
    'arrow 50 undefined 0',
    'display: block; height: 6px; left: 50px; position: absolute; top: 0px; transform-origin: center 0px; transform: rotate(180deg); width: 10px',
    'margins 0px 0px 0px 0px ',
  ],
  'a padding': [
    'right center at 65, 12',
    'room W-77, H-24',
    'from 0px 50%',
    'data floating-ui left right fixed 65, 12',
    'margins 0px 0px 0px 0px ',
  ],
  'a padding for each side': [
    'top center at W-130, H-65',
    'room W-30, H-25',
    'from 50% 40px',
    'data floating-ui bottom top fixed W-130, H-65',
    'margins 0px 0px 0px 0px ',
  ],
  'partly sticky': [
    'bottom center at 65, 25',
    'room W-180, H-180',
    'from 50% 0px',
    'data floating-ui bottom bottom fixed 65, 25',
    'margins 0px 0px 0px 0px hidden',
  ],
  'flips only the side': [
    'bottom end at 0, 25',
    'room W-0, H-25',
    'from 100% 0px',
    'data floating-ui top-end bottom-end fixed 0, 25',
    'margins 0px 0px 0px 0px ',
  ],
  'flips no side': [
    'top start at 5, -35',
    'room W-0, 5',
    'from 0% 40px',
    'data floating-ui top-end top-start fixed 5, -35',
    'margins 0px 0px 0px 0px ',
  ],
  'keeps its alignment': [
    'bottom end at 0, 25',
    'room W-0, H-25',
    'from 100% 0px',
    'data floating-ui top-end bottom-end fixed 0, 25',
    'margins 0px 0px 0px 0px ',
  ],
  absolute: [
    'bottom center at 380, 320',
    'room W-0, H-320',
    'from 50% 0px',
    'data floating-ui bottom bottom absolute 380, 320',
    'margins 0px 0px 0px 0px ',
  ],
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

  async function placeAll(fallback: boolean): Promise<Record<string, string[]>> {
    globalThis.JOINERY_ANCHOR_FALLBACK = fallback
    const seen: Record<string, string[]> = {}
    for (const [name, options] of Object.entries(CASES)) seen[name] = await place(options)
    return seen
  }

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

  test('with CSS anchor positioning, where the options allow it', async function () {
    if (!supportsAnchorPositioning()) {
      await the(supportsAnchorPositioning()).should.be.false()
      return
    }
    const seen = await placeAll(false)
    await the(seen).should.deep.equal(PLACED)
  })

  test('with Floating UI', async function () {
    const seen = await placeAll(true)
    await the(seen).should.deep.equal(FALLBACK)
  })
})
