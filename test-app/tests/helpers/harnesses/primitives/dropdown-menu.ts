import { click, triggerEvent } from '@ember/test-helpers'
import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The menu (`role="menu"`) that holds `element`: a submenu trigger's parent menu. */
export function menuOf(element: Element): HTMLElement {
  return element.closest<HTMLElement>('[role=menu]')!
}

/** The primitive dropdown menu, with the elements in its content and items that the tests read. */
export class MenuHarness extends DropdownMenuHarness {
  /** Whether the trigger is disabled, as the `:disabled` CSS state gives it. */
  get isTriggerDisabled(): boolean {
    return this.trigger.matches(':disabled')
  }

  /** The elements in the content that match `selector`. */
  #inContent(selector: string): HTMLElement[] {
    return [...(this.content?.querySelectorAll<HTMLElement>(selector) ?? [])]
  }

  /** The groups (`role="group"`) in the content. */
  get groups(): HTMLElement[] {
    return this.#inContent('[role=group]')
  }

  /** The first separator (`role="separator"`) in the content. */
  get firstSeparator(): HTMLElement | null {
    return this.#inContent('[role=separator]')[0] ?? null
  }

  /** The radio groups in the content, by their `radio-group` part. */
  get radioGroups(): HTMLElement[] {
    return this.#inContent('[data-test-jn-part=radio-group]')
  }

  /** The arrows (`svg.arrow`) in the content. */
  get arrows(): HTMLElement[] {
    return this.#inContent('svg.arrow')
  }

  /** The `.check` indicator that the test puts in the item `label`. */
  checkOf(label: string): HTMLElement | null {
    return this.item(label).querySelector<HTMLElement>('.check')
  }

  /** The `item-indicator` part in the item `label`. */
  indicatorOf(label: string): HTMLElement | null {
    return this.item(label).querySelector<HTMLElement>('[data-test-jn-part=item-indicator]')
  }

  /** Clicks the item `label` with @ember/test-helpers, as a user does, also when it is disabled. */
  async clickItem(label: string): Promise<void> {
    await click(this.item(label))
  }

  /** Sends a mouse `pointerdown` or `pointerup` with the main button to `target`, or the trigger. */
  async pointer(type: 'pointerdown' | 'pointerup', target: Element = this.trigger): Promise<void> {
    await triggerEvent(target, type, { button: 0, pointerType: 'mouse' })
  }
}
