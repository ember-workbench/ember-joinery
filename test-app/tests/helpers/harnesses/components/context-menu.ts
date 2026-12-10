import { ContextMenuHarness } from '@ember-joinery/test-support'

/** A context menu, with the parts of its open content that have no harness getter. */
export class StyledContextMenuHarness extends ContextMenuHarness {
  /** The first element with `data-slot="<slot>"` in `within` (the open content), or `null`. */
  slot(slot: string, within: Element | null = this.content): Element | null {
    return within?.querySelector(`[data-slot="${slot}"]`) ?? null
  }

  /** The check indicator of the item with this label, or `null`. */
  indicator(label: string): Element | null {
    return this.item(label).querySelector('.jn-context-menu-item-indicator')
  }
}
