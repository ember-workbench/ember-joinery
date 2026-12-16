import { SplitViewHarness } from '@ember-joinery/test-support'

/** A split view: a page object, with the test's own buttons and the box around the view. */
export class SplitViewPage extends SplitViewHarness {
  /** The test's button with the attribute `data-test-<name>`. */
  button(name: string): HTMLElement {
    const button = this.element.querySelector<HTMLElement>(`[data-test-${name}]`)
    if (!button) throw new Error(`no button "${name}" in ${this}`)
    return button
  }

  /** Clicks the test's button with the attribute `data-test-<name>`. */
  async clickButton(name: string): Promise<void> {
    await this.locate(this.button(name)).click()
  }

  /** The first link in the detail column. */
  get detailLink(): HTMLElement {
    return this.detail.querySelector('a')!
  }

  /** The first button in the sidebar. */
  get sidebarButton(): HTMLElement {
    return this.sidebar.querySelector('button')!
  }

  /** The box that holds the columns, beside the shell rail. */
  get group(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-jn-split-view-group]')!
  }

  /** The `tabindex` of the box that scrolls in each column, in order. */
  get scrollerTabIndexes(): (string | null)[] {
    return [...this.element.querySelectorAll('[data-jn-split-view-scroller]')].map(scroller =>
      scroller.getAttribute('tabindex'),
    )
  }

  /** The test's box around the view, whose width the test changes. */
  get box(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-test-box]')!
  }
}
