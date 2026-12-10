import { focus, triggerEvent } from '@ember/test-helpers'
import { ComboboxHarness } from '@ember-joinery/test-support'

/** The combobox, with the elements that the tests read and the one press they make by hand. */
export class Combo extends ComboboxHarness {
  /** The indicator in the item with this label, or `null`. */
  indicatorOf(label: string): HTMLElement | null {
    return this.item(label).querySelector('[data-test-jn-part="item-indicator"]')
  }

  /** The first `chips` part in the page, or `null`. */
  get chipsElement(): HTMLElement | null {
    return document.querySelector('[data-test-jn-part="chips"]')
  }

  /** The first `separator` part in the page, or `null`. */
  get separator(): HTMLElement | null {
    return document.querySelector('[data-test-jn-part="separator"]')
  }

  /** A `mousedown` on the input, and then focus on it: the reverse of `open()`. */
  async pressThenFocusInput(): Promise<void> {
    await triggerEvent(this.input!, 'mousedown', { button: 0 })
    await focus(this.input!)
  }
}
