import { SidebarHarness } from '@ember-joinery/test-support'

/** The sidebar, with the chevron of each menu button. */
export class RtlSidebar extends SidebarHarness {
  chevronOf(label: string): SVGElement {
    return this.menuButton(label).element.querySelectorAll('svg')[1]!
  }
}
