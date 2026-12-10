import { BreadcrumbHarness, DialogHarness, SidebarHarness } from '@ember-joinery/test-support'

/** The settings dialog, as a page object: its sidebar of sections and its breadcrumb. */
export class SettingsDialog extends DialogHarness {
  get sidebar(): SidebarHarness {
    return new SidebarHarness({ within: this.content! })
  }

  get breadcrumb(): BreadcrumbHarness {
    return new BreadcrumbHarness({ within: this.content! })
  }

  /** The main area of the dialog, beside the sidebar. */
  get main(): HTMLElement {
    return this.content!.querySelector('main')!
  }

  get mainHeight(): number {
    return this.main.offsetHeight
  }

  get contentWidth(): number {
    return this.content!.offsetWidth
  }

  get contentHeight(): number {
    return this.content!.offsetHeight
  }

  /** The placeholders in the panel. */
  get placeholders(): Element[] {
    return Array.from(this.panel.children)
  }

  /** Whether the panel scrolls. */
  get panelScrolls(): boolean {
    return this.panel.scrollHeight > this.panel.clientHeight
  }

  /** The panel beside the sidebar, which scrolls. */
  get panel(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('main > .overflow-y-auto')!
  }
}
