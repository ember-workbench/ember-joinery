import { SidebarHarness } from '@ember-joinery/test-support'

/** A sidebar, with getters for the upstream slots that its harness does not name. */
export class Sidebar extends SidebarHarness {
  /** The first element with `data-slot="<name>"` in the sidebar, or in `within`. */
  slot(name: string, within: Element = this.element): HTMLElement | null {
    return within.querySelector<HTMLElement>(`[data-slot="${name}"]`)
  }

  /** The gap that holds the sidebar's room on the page. */
  get gap(): HTMLElement | null {
    return this.slot('sidebar-gap', this.panel!)
  }

  /** The inner box of the panel, which has the sidebar colour. */
  get inner(): HTMLElement | null {
    return this.slot('sidebar-inner', this.panel!)
  }

  /** The icon of the trigger. */
  get triggerIcon(): SVGElement | null {
    return this.trigger.querySelector('svg')
  }

  /** The column inside the mobile sheet. */
  get mobileInner(): HTMLElement | null {
    return this.panel?.querySelector<HTMLElement>('.jn-sidebar-mobile-inner') ?? null
  }

  /** The paragraph in the inset. */
  get insetParagraph(): HTMLElement | null {
    return this.inset?.querySelector('p') ?? null
  }

  /** The `icon` or `text` part of a menu skeleton. */
  skeletonPart(skeleton: Element, name: 'icon' | 'text'): HTMLElement | null {
    return skeleton.querySelector<HTMLElement>(`[data-sidebar="menu-skeleton-${name}"]`)
  }
}
