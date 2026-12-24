import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The Typography page and its parity route: the bare elements of the examples. */
export class TypographyPageHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The stage of the parity route. */
  get stage(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity]')
  }

  /** The list on the parity route's stage. */
  get list(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] ul')
  }

  /** The `<h2>` on the parity route's stage. */
  get heading(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] h2')
  }

  /** The table on the parity route's stage. */
  get table(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] table')
  }

  /** The first header cell on the parity route's stage. */
  get headerCell(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-parity] th')
  }

  /** The list of an example in the guide's frame. */
  listIn(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-example="${example}"] ul`)
  }

  /** The `<h1>` of an example in the guide's frame. */
  titleIn(example: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`[data-example="${example}"] h1`)
  }

  /** The value `--border` resolves to on the stage, as a computed colour. */
  get borderColour(): string {
    const probe = document.createElement('span')
    probe.style.color = 'var(--border)'
    this.stage!.append(probe)
    const colour = getComputedStyle(probe).color
    probe.remove()
    return colour
  }

  /** The top margin that a bare `<p>` gets on the stage. */
  get bareParagraphMargin(): string {
    const probe = document.createElement('p')
    this.stage!.append(probe)
    const margin = getComputedStyle(probe).marginTop
    probe.remove()
    return margin
  }
}
