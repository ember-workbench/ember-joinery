import { click } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { accessibleName } from './-private/checkable.ts'

/** An item's label: its text without its badge. */
function labelOf(item: Element): string {
  return [...item.childNodes]
    .filter(node => !(node as Element).hasAttribute?.('data-test-jn-part'))
    .map(node => node.textContent ?? '')
    .join(' ')
    .replace(/\s+/g, ' ')
    .trim()
}

const isCurrent = (item: Element): boolean =>
  item.getAttribute('aria-current') === 'page' || item.classList.contains('active')

/**
 * Drives a `<TabBar>` from `@ember-joinery/ember`: reads its items, the current one and their
 * badges, and follows an item.
 *
 *   const tabs = new TabBarHarness('main') // <TabBar @name="main">
 *   assert.deepEqual(tabs.labels, ['Home', 'Inbox', 'Settings'])
 *   await tabs.select('Inbox')
 *   assert.strictEqual(tabs.badgeOf('Inbox'), '3')
 */
export class TabBarHarness extends Harness {
  static override component = 'tab-bar'

  /** The name of the `<nav>`: its `aria-label`. */
  get label(): string {
    return accessibleName(this.element)
  }

  /** Its variant: `bar` or `floating`. A `top` bar is always `floating`. */
  get variant(): string | null {
    return this.element.getAttribute('data-variant')
  }

  /** Its placement: `bottom` or `top`. */
  get placement(): string | null {
    return this.element.getAttribute('data-placement')
  }

  /** Whether it is minimized. */
  get isMinimized(): boolean {
    return this.element.hasAttribute('data-minimized')
  }

  /** Its items, in order. The search is not one of them. */
  get items(): HTMLElement[] {
    return this.parts('item')
  }

  /** The label of each item, in order, without its badge. */
  get labels(): string[] {
    return this.items.map(labelOf)
  }

  /** The label of the current item (`aria-current="page"` or the `active` class), or `null`. */
  get current(): string | null {
    const item = this.items.find(isCurrent)
    return item ? labelOf(item) : null
  }

  /** The search item, or `null`. */
  get search(): HTMLElement | null {
    return this.parts('search')[0] ?? null
  }

  /** The accessory, or `null`. */
  get accessory(): HTMLElement | null {
    return this.parts('accessory')[0] ?? null
  }

  /** The item with this label. Throws when there is none. */
  item(label: string): HTMLElement {
    const item = this.items.find(candidate => labelOf(candidate) === label)
    if (!item) throw new Error(`Joinery harness: no item "${label}" in ${this}`)
    return item
  }

  /** The text of an item's badge: `''` for a dot, `null` when the item has no badge. */
  badgeOf(label: string): string | null {
    const badge = this.item(label).querySelector('[data-test-jn-part="badge"]')
    return badge ? (badge.textContent ?? '').trim() : null
  }

  /** Clicks the item with this label. */
  async select(label: string): Promise<void> {
    await click(this.item(label))
  }
}
