import { PopoverHarness } from '@ember-joinery/test-support'

/** A popover, with the content's own slots and the buttons that a test puts in it. */
export class Popover_ extends PopoverHarness {
  #slot(name: string): HTMLElement | null {
    return (this.content ?? this.element).querySelector<HTMLElement>(`[data-slot="${name}"]`)
  }

  /** The content's header slot. */
  get header() {
    return this.#slot('popover-header')
  }

  /** The content's title slot. */
  get titleElement() {
    return this.#slot('popover-title')
  }

  /** The content's description slot. */
  get descriptionElement() {
    return this.#slot('popover-description')
  }

  /** The Anchor. It renders beside the content, so look in the whole document. */
  get anchor() {
    return document.querySelector<HTMLElement>('[data-slot="popover-anchor"]')
  }

  /** The button in the content with this id. */
  button(id: string): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>(`[id="${id}"]`) ?? null
  }
}
