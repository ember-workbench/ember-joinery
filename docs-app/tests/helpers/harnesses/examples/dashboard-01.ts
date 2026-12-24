import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'
import {
  DrawerHarness,
  SelectHarness,
  SidebarHarness,
  TabsHarness,
} from '@ember-joinery/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'

/** The block's sidebar, with the page header in its inset. */
export class DashboardSidebar extends SidebarHarness {
  get pageHeader(): HTMLElement {
    return this.inset!.querySelector('header')!
  }

  get pageTitle(): HTMLHeadingElement | null {
    return this.pageHeader.querySelector('h1')
  }
}

/** The block's table, as a page object: its sections, their handles, and its pagination. */
export class Sections extends DataTableHarness {
  /** Each row's header, top to bottom. */
  get headers(): string[] {
    return this.column('header')
  }

  /** The drag handle of row `index` on this page. */
  handle(index: number): HTMLButtonElement {
    return this.cell(index, 'drag').querySelector('button')!
  }

  /** The table's live region, which says each step of a drag. */
  get announcement(): string {
    return this.element.querySelector('[aria-live]')?.textContent?.trim() ?? ''
  }

  /** "Page 1 of 7". */
  get pageText(): string {
    const text = [...this.element.querySelectorAll('.text-sm.font-medium')].find(element =>
      element.textContent?.includes('Page'),
    )
    return text?.textContent?.replace(/\s+/g, ' ').trim() ?? ''
  }

  get selectionText(): string {
    const text = [...this.element.querySelectorAll('.text-muted-foreground')].find(element =>
      element.textContent?.includes('row(s) selected'),
    )
    return text?.textContent?.replace(/\s+/g, ' ').trim() ?? ''
  }

  get rowsPerPage(): SelectHarness {
    return this.findAll(SelectHarness).find(select => select.trigger.id === 'rows-per-page')!
  }

  get views(): TabsHarness {
    return new TabsHarness({ within: this })
  }

  /** The View select, which stands in for the tabs below the `@4xl/main` breakpoint. */
  get viewSelect(): SelectHarness {
    return this.findAll(SelectHarness).find(select => select.trigger.id === 'view-selector')!
  }

  /** The element that `handle`'s `aria-describedby` names: the drag instructions. */
  instructionsFor(handle: HTMLElement): HTMLElement | null {
    return handle.ownerDocument.getElementById(handle.getAttribute('aria-describedby')!)
  }

  /** The inline `transform` of row `index` on this page, which a drag sets. */
  transformOf(index: number): string {
    return this.row(index).style.transform
  }

  /** The text of each view tab, with its count. */
  get viewTriggerTexts(): string[] {
    return this.views.triggers.map(
      trigger => trigger.textContent?.replace(/\s+/g, ' ').trim() ?? '',
    )
  }

  /** The drawer each row's header opens. */
  viewer(index: number): DrawerHarness {
    return new DrawerHarness({ within: this.cell(index, 'header') })
  }
}

/** Shows the example at 375px, and gives the frame's body once its chart renders in it. */
export function phonePage(): Promise<HTMLElement> {
  return new GuideFrame().phoneBody('[data-slot="chart"] svg')
}
