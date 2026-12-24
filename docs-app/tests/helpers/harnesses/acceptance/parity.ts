import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The parity route: one example on its stage, with no guide around it. */
export class ParityHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  #first(selector: string): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(selector)
  }

  /** The `<html>` element, where the route puts the colour scheme. */
  get page(): HTMLElement {
    return document.documentElement
  }

  /** The stage the example renders in. */
  get stage(): HTMLElement | null {
    return this.#first('[data-parity]')
  }

  /** The stage, when it shows the example with this name. */
  stageOf(example: string): HTMLElement | null {
    return this.#first(`[data-parity="${example}"]`)
  }

  /** The note the route shows for an example that does not exist. */
  missing(example: string): HTMLElement | null {
    return this.#first(`[data-parity-missing="${example}"]`)
  }

  /** The first `<button>` on the stage. */
  get firstButton(): HTMLElement | null {
    return this.#first('[data-parity] button')
  }

  /** The Button component of a button example. */
  get button(): HTMLElement | null {
    return this.#first('[data-parity] [data-slot="button"]')
  }

  /** The card of a chart example, right on the stage. */
  get card(): HTMLElement | null {
    return this.#first('[data-parity] > [data-slot="card"]')
  }

  /** The surface a chart on the stage draws on. */
  get chartSurface(): SVGElement | null {
    return this.element.querySelector<SVGElement>(
      '[data-parity] [data-slot="chart"] svg.recharts-surface',
    )
  }

  /** The guide's example frame. */
  get exampleFrame(): HTMLElement | null {
    return this.#first('[data-test-example]')
  }

  /** The guide's header. */
  get header(): HTMLElement | null {
    return this.#first('.guide-header')
  }

  /** The guide's sidebar. */
  get sidebar(): HTMLElement | null {
    return this.#first('.guide-sidebar')
  }

  /** The box-sizing that a new `<div>` gets inside the stage. */
  get boxSizingInStage(): string {
    const box = document.createElement('div')
    this.stage!.append(box)
    const sizing = getComputedStyle(box).boxSizing
    box.remove()
    return sizing
  }
}
