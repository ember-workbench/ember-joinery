import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  DropdownMenuHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PageHarness,
  TabBarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element) => element.textContent!.trim()

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-test-jn="tab-bar"]')
}

/** The shell, as a page object: the frame is its root. */
export class Shell extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The level-1 links, in the header. */
  get sections(): HTMLElement[] {
    return [...this.header.querySelectorAll<HTMLElement>('nav a')]
  }

  /** The level-2 links: in the sidebar, or in the first screen of a phone's tab. */
  get pages(): HTMLElement[] {
    const region = this.has('sidebar') ? this.sidebar : this.main
    return [...region.querySelectorAll<HTMLElement>('ul a')]
  }

  get sectionNames(): string[] {
    return this.sections.map(text)
  }

  get pageNames(): string[] {
    return this.pages.map(text)
  }

  /** Whether the user menu is in the header. */
  get userMenuInHeader(): boolean {
    return this.header.contains(this.user.trigger)
  }

  /** Whether the tab bar is in the footer. */
  get tabsInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }

  link(links: HTMLElement[], label: string): HTMLElement {
    return links.find(link => text(link) === label)!
  }
}
