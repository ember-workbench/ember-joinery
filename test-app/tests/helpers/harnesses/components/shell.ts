import { click } from '@ember/test-helpers'
import { AppShellHarness } from '@ember-joinery/test-support'

/**
 * The box of an element in CSS pixels. The test container is drawn at half size, so a
 * rectangle of the screen is not in the pixels of the layout.
 */
export function cssBox(element: Element) {
  const container = element.ownerDocument.getElementById('ember-testing')!
  const scale = container.getBoundingClientRect().width / container.offsetWidth
  const { left, top, right, bottom, width, height } = element.getBoundingClientRect()
  const [l, t, r, b, w, h] = [left, top, right, bottom, width, height].map(n => n / scale)
  return { left: l!, top: t!, right: r!, bottom: b!, width: w!, height: h! }
}

/** Whether two lengths are the same, to the pixel that a browser rounds. */
export const near = (a: number, b: number) => Math.abs(a - b) < 1.5

/** The shell of the tests, as a page object: its content, its focus and its mirror. */
export class ShellPage extends AppShellHarness {
  /** The element that has focus, or `null`. */
  get focused(): Element | null {
    return this.element.ownerDocument.activeElement
  }

  /** The overlay that the machine of the shell has on top (`data-overlay`), or `null`. */
  get overlay(): string | null {
    return this.element.getAttribute('data-overlay')
  }

  /** Presses the plain button of the content with this text. */
  async pressInMain(text: string): Promise<void> {
    const button = [...this.main.querySelectorAll('button')].find(
      button => button.textContent.trim() === text,
    )
    if (!button) throw new Error(`no button "${text}" in the content of ${this}`)
    await click(button)
  }

  /** The video in the content. */
  get video(): HTMLVideoElement {
    return this.main.querySelector('video')!
  }

  /** The part of the copy in the mirror that matches `selector`. */
  inMirror(selector: string): HTMLElement {
    return this.mirrorCopy!.querySelector<HTMLElement>(selector)!
  }

  /** The `name` of each input of the copy in the mirror, or `null` for an input with none. */
  get mirrorInputNames(): (string | null)[] {
    return [...this.mirrorCopy!.querySelectorAll('input')].map(input => input.getAttribute('name'))
  }

  /** How many parts of the mirror are active, or are found by a harness. */
  get mirrorActiveParts(): number {
    return this.mirror!.querySelectorAll(
      '[tabindex], [name], [data-test-jn], [data-jn-rail-button]',
    ).length
  }

  /** The drawing of the icon of a control of the rail. */
  iconOf(control: Element): string {
    return control.querySelector('svg')!.innerHTML
  }

  /** The name that a control of the rail shows beside its icon, on a desktop. */
  labelOf(control: Element): HTMLElement {
    return control.querySelector<HTMLElement>('[data-jn-rail-label]')!
  }
}
