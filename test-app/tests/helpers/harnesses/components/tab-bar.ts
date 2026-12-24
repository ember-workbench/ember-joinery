import { TabBarHarness } from '@ember-joinery/test-support'

/** A tab bar: a page object, with the parts of its items and the scroll container around it. */
export class TabBarPage extends TabBarHarness {
  /** The label element of the item at this index. */
  labelElement(index: number): HTMLElement {
    return this.items[index]!.querySelector('span')!
  }

  /** The badge of the item with this label. */
  badge(label: string): HTMLElement | undefined {
    const item = this.item(label)
    return this.parts('badge').find(part => item.contains(part))
  }

  /** The visually hidden text of the badge of the item with this label. */
  badgeLabel(label: string): HTMLElement | undefined {
    const item = this.item(label)
    return this.parts('badge-label').find(part => item.contains(part))
  }

  /** The icon of the search item. */
  get searchIcon(): SVGElement | null {
    return this.search!.querySelector('svg')
  }

  /** The test's scroll container around the bar, `#scroller`. */
  get scroller(): HTMLElement {
    return this.element.closest<HTMLElement>('#scroller')!
  }
}
