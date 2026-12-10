import { Harness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/** The test's root element. */
export class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The header cells. */
  get headers(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('th')]
  }

  /** The text of each header cell. */
  get headerTexts(): string[] {
    return this.headers.map(th => th.textContent!.trim())
  }

  /** The rows of the body. */
  get rows(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('tbody tr')]
  }

  /** The layout width of the table. */
  get tableWidth(): number {
    return this.element.querySelector('table')!.offsetWidth
  }

  /** The inner width of the box around the table. */
  get wrapperWidth(): number {
    return this.element.querySelector('div')!.clientWidth
  }
}
