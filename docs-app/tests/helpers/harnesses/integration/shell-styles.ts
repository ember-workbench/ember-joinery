import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

const SIDES = ['Top', 'Right', 'Bottom', 'Left'] as const

/** The guide's stage, with the shell the test renders in it. */
export class StageHarness extends Harness {
  /** The stage element, which the test renders. */
  override get element(): HTMLElement {
    return getRootElement().querySelector<HTMLElement>('.guide-stage')!
  }

  /** What in the rendered shell relies on preflight, one line for each element. */
  get reliesOnPreflight(): string[] {
    return reliesOnPreflight(this.element.querySelectorAll<HTMLElement>('*'))
  }
}

/** What in `elements` relies on preflight, one line for each element. */
function reliesOnPreflight(elements: Iterable<HTMLElement>): string[] {
  const found: string[] = []
  for (const element of elements) {
    if (element.closest('[data-slot]')) continue
    const style = getComputedStyle(element)
    const tag = `<${element.localName} class="${element.getAttribute('class') ?? ''}">`
    const uncoloured = SIDES.filter(
      side =>
        parseFloat(style[`border${side}Width`]) > 0 &&
        style[`border${side}Style`] !== 'none' &&
        style[`border${side}Color`] === style.color,
    )
    if (uncoloured.length) found.push(`a border in the text colour: ${tag}`)
    const fullSize = /(^|\s)(h|w|size)-full(\s|$)/.test(element.className)
    const insets =
      parseFloat(style.paddingTop) +
      parseFloat(style.paddingLeft) +
      parseFloat(style.borderTopWidth)
    if (fullSize && insets > 0 && style.boxSizing === 'content-box') {
      found.push(`full size, padded, from its content edge: ${tag}`)
    }
  }
  return found
}
