import { SidebarHarness } from '@ember-joinery/test-support'

/** The sidebar, with the submenu around each link. */
export class DocsSidebar extends SidebarHarness {
  /** The submenu that holds the link with this text. */
  submenuOf(label: string): HTMLElement | null {
    return this.menuSubButton(label).element.closest('[data-slot="sidebar-menu-sub"]')
  }
}
