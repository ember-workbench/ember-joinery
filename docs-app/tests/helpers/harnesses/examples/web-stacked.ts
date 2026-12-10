import { click, getRootElement, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  CardHarness,
  DropdownMenuHarness,
  Harness,
  PageHarness,
  SheetHarness,
  child,
} from '@ember-joinery/test-support'

export const texts = (links: Iterable<Element>) => [...links].map(link => link.textContent?.trim())

/** The guide's example frame, with its width switcher. */
export class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The document of the frame at 375px, once it shows. */
  get phoneDocument(): Document | null | undefined {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')?.contentDocument
  }

  /** Shows the example at 375px, and waits for the page title in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneDocument?.querySelector('[data-jn-page-title]'))
    return this.phoneDocument!.body
  }
}

/** The shell, as a page object: the frame, its page, the phone's menu and the user menu. */
export class Shell extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness
  @child(SheetHarness) declare menu: SheetHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness

  /** The cards of the page. */
  get cards(): CardHarness[] {
    return this.page.findAll(CardHarness)
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The primary navigation, in the header. */
  get nav(): HTMLElement {
    return this.header.querySelector<HTMLElement>('nav[aria-label="Primary"]')!
  }

  /** The links of the primary navigation. */
  get navLinks(): HTMLAnchorElement[] {
    return [...this.nav.querySelectorAll<HTMLAnchorElement>('a')]
  }

  /** The text of each link of the primary navigation. */
  get navTexts(): (string | undefined)[] {
    return texts(this.navLinks)
  }

  /** The links of the navigation in the phone's menu. */
  get menuLinks(): HTMLAnchorElement[] {
    return [...this.menu.content!.querySelectorAll<HTMLAnchorElement>('nav a')]
  }

  /** The text of each link in the phone's menu. */
  get menuTexts(): (string | undefined)[] {
    return texts(this.menuLinks)
  }

  /** A link of the primary navigation, by its text. */
  link(label: string, within: Element = this.nav): HTMLAnchorElement {
    const links = [...within.querySelectorAll<HTMLAnchorElement>('a')]
    return links.find(link => link.textContent?.trim() === label)!
  }

  /** Clicks a link of the primary navigation, or of the element given, by its text. */
  async follow(label: string, within: Element = this.nav): Promise<void> {
    await click(this.link(label, within))
  }
}
