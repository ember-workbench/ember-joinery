import { NavigationMenuHarness } from '@ember-joinery/test-support'

/** The styled menu, with the elements inside its parts that a test of its look reads. */
export class Nav extends NavigationMenuHarness {
  /** The items of the list. */
  get items(): HTMLElement[] {
    return [...this.list.querySelectorAll<HTMLElement>('[data-slot="navigation-menu-item"]')]
  }

  /** How many items the list has. */
  get itemCount(): number {
    return this.items.length
  }

  /** The first item of the list, or `null`. */
  get firstItem(): HTMLElement | null {
    return this.items[0] ?? null
  }

  /** The chevron icon of the trigger with the label `label`. */
  triggerIconOf(label: string): SVGSVGElement | null {
    return this.trigger(label).querySelector('svg.jn-navigation-menu-trigger-icon')
  }

  /** The first svg in the trigger with the label `label`: its chevron. */
  chevronOf(label: string): SVGSVGElement | null {
    return this.trigger(label).querySelector('svg')
  }

  /** The wrappers that the menu renders around its viewport. */
  get viewportWrappers(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('.jn-navigation-menu-viewport-wrapper')]
  }

  /** The wrapper of the viewport, or `null` when the menu renders none. */
  get viewportWrapper(): HTMLElement | null {
    return this.viewportWrappers[0] ?? null
  }

  /** How many viewport wrappers the menu renders. */
  get viewportWrapperCount(): number {
    return this.viewportWrappers.length
  }

  /** The arrow inside the indicator, or `null` while there is no indicator. */
  get indicatorArrow(): HTMLElement | null {
    return this.indicator?.querySelector('.jn-navigation-menu-indicator-arrow') ?? null
  }
}
