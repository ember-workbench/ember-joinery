import { SidebarHarness } from '@ember-joinery/test-support'

/** The sidebar, with the footer that holds the account button. */
export class AccountSidebar extends SidebarHarness {
  get footer(): HTMLElement | null {
    return this.menuButton('Username').element.closest('[data-slot="sidebar-footer"]')
  }

  get inner(): HTMLElement | null {
    return this.footer?.closest('[data-slot="sidebar-inner"]') ?? null
  }
}
