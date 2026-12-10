import { NavigationMenuHarness } from '@ember-joinery/test-support'

/** The menu primitive, with the elements that give its contents to assistive technology. */
export class Nav extends NavigationMenuHarness {
  /** How many `<li>` elements the list holds. */
  get listItemCount(): number {
    return this.list.querySelectorAll('li').length
  }

  /** The list item of the trigger with the label `label`. */
  itemOf(label: string): HTMLLIElement | null {
    return this.trigger(label).closest('li')
  }

  /** The element that owns the content with the id `contentId` (`aria-owns`), or `null`. */
  ownerOf(contentId: string, label?: string): Element | null {
    const scope = label === undefined ? this.element : this.itemOf(label)
    return scope?.querySelector(`[aria-owns="${contentId}"]`) ?? null
  }

  /** The first element in the menu that owns a content (`aria-owns`), or `null`. */
  get anyOwner(): Element | null {
    return this.element.querySelector('[aria-owns]')
  }

  /** How many focus proxies the menu renders, or the item of the trigger `label` renders. */
  focusProxyCount(label?: string): number {
    const scope = label === undefined ? this.element : this.itemOf(label)
    return scope?.querySelectorAll('[data-test-jn-part="focus-proxy"]').length ?? 0
  }
}
