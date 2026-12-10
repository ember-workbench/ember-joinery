import { RootHarness } from 'test-app/tests/helpers/fixture'
import { BreadcrumbHarness, DialogHarness, SidebarHarness } from '@ember-joinery/test-support'

/** The settings dialog the demo opens at /settings, as a page object. */
export class SettingsDialog extends DialogHarness {
  static override named = 'settings'

  /** The sidebar of sections in the dialog. */
  get sections(): SidebarHarness {
    return new SidebarHarness({ within: this.content! })
  }

  /** The breadcrumb at the top of the dialog. */
  get breadcrumb(): BreadcrumbHarness {
    return new BreadcrumbHarness({ within: this.content! })
  }

  /** The panel beside the sections, which scrolls. */
  get panel(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('.overflow-y-auto[tabindex="0"]')!
  }

  /** The section the dialog shows: its active link, and the breadcrumb's page. */
  get section(): string | undefined {
    return this.sections.menuButtons.find(button => button.isActive)?.label
  }
}

/** The demo's sidebar, with the header of its inset. */
export class DemoSidebar extends SidebarHarness {
  static override named = 'demo'

  /** The header at the top of the inset. */
  get header(): HTMLElement | null {
    return this.inset?.querySelector('header') ?? null
  }
}

/** The test root, with the demo's root `[data-jn-demo]` that holds the dashboard or a shell. */
export class Demo extends RootHarness {
  /** The demo's root element. */
  get root(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-jn-demo]')!
  }

  /** The `<main>` elements in the demo. */
  get mains(): HTMLElement[] {
    return [...this.root.querySelectorAll('main')]
  }

  /** The first heading of the demo. */
  get heading(): HTMLElement | null {
    return this.root.querySelector('h1')
  }

  /** The first element with a material, as a shell's bar has. */
  get bar(): HTMLElement | null {
    return this.root.querySelector('.jn-material')
  }

  /** The message that says no shell has this name, or any name. */
  missingShell(name?: string): HTMLElement | null {
    const value = name === undefined ? '' : `="${name}"`
    return this.element.querySelector(`[data-demo-shell-missing${value}]`)
  }
}
