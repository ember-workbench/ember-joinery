import {
  DropdownMenuHarness,
  SidebarHarness,
  child,
  type SidebarMenuButtonHarness,
} from '@ember-joinery/test-support'

/** The demo's sidebar, as a page object: its team switcher and its user's menu. */
export class AppSidebar extends SidebarHarness {
  @child(DropdownMenuHarness, { index: 0 }) declare teams: DropdownMenuHarness
  @child(DropdownMenuHarness, { index: 4 }) declare account: DropdownMenuHarness

  get playground(): SidebarMenuButtonHarness {
    return this.menuButton('Playground')
  }

  /** The second group: Projects. */
  get projects(): HTMLElement {
    return this.element.querySelectorAll<HTMLElement>('[data-slot="sidebar-group"]')[1]!
  }

  /** The page header in the inset. */
  get pageHeader(): HTMLElement {
    return this.inset!.querySelector('header')!
  }

  /** Ends the animations on the page, so that the sizes are the last ones. */
  finishAnimations(): void {
    for (const animation of document.getAnimations()) animation.finish()
  }
}
