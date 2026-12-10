import { SidebarHarness } from '@ember-joinery/test-support'

/** A Sidebar: a page object, with the panel inside its container. */
export class Nav extends SidebarHarness {
  /** The panel that draws the sidebar's fill (`data-slot="sidebar-inner"`). */
  get inner(): HTMLElement {
    return this.container!.querySelector<HTMLElement>('[data-slot="sidebar-inner"]')!
  }
}
