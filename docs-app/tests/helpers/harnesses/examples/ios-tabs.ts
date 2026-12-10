import { click, getRootElement, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  Harness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  TabBarHarness,
  child,
} from '@ember-joinery/test-support'

/** The shell, as a page object: the frame, the tab bar, and the stack of the current tab. */
export class Shell extends AppShellHarness {
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the tab bar is in the footer. */
  get tabsInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }

  /** Clicks the search tab. */
  async openSearch(): Promise<void> {
    await click(this.tabs.search!)
  }

  /** Sets the height of the shell, as a short window does. */
  resize(height: string): void {
    this.element.style.height = height
  }

  /** Scrolls the content to `top`, and waits for the scroll event. */
  async scrollMainTo(top: number): Promise<void> {
    const done = scrolled(this.main)
    this.main.scrollTop = top
    await done
  }
}

export const scrolled = (element: Element) =>
  new Promise(resolve => element.addEventListener('scroll', resolve, { once: true }))

/** The guide's example frame, with its width switcher. */
export class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The document of the frame at 375px, once it shows. */
  get phoneDocument(): Document | null | undefined {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')?.contentDocument
  }

  /** Shows the example at 375px, and waits for the first item in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneDocument?.querySelector('[data-test-jn="item"]'))
    return this.phoneDocument!.body
  }
}
