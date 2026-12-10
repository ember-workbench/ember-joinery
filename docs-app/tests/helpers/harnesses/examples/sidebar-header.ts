import { SidebarHarness } from '@ember-joinery/test-support'

/** The sidebar, with a check on where an element is in it. */
export class WorkspaceSidebar extends SidebarHarness {
  /** Whether `element` is inside the sidebar's header. */
  isInHeader(element: Element): boolean {
    return Boolean(element.closest('[data-slot="sidebar-header"]'))
  }
}
