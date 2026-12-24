import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  InputHarness,
  PageHarness,
  SidebarHarness,
  SplitViewHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
export class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(SplitViewHarness, 'contacts') declare split: SplitViewHarness
  @child(PageHarness) declare page: PageHarness
  @child(InputHarness, 'search') declare search: InputHarness

  /** The title of the screen: the shell's one `<h1>`. */
  get title(): string {
    return this.frame.header.querySelector('h1')!.textContent!.trim()
  }

  /** The links of the list column, one for each contact. */
  get rows(): HTMLElement[] {
    return [...this.split.sidebar.querySelectorAll<HTMLElement>('ul a')]
  }

  /** The name of each contact in the list. */
  get rowNames(): string[] {
    return this.rows.map(row => row.querySelector('[data-name]')!.textContent!.trim())
  }

  row(contact: string): HTMLElement {
    return this.rows[this.rowNames.indexOf(contact)]!
  }

  /** The height of the split view's back button now, or 0 without one. */
  get backButtonHeight(): number {
    return this.split.backButton?.getBoundingClientRect().height ?? 0
  }

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }
}
