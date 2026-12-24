import { click, getRootElement, waitUntil } from '@ember/test-helpers'
import {
  AccordionHarness,
  AppShellHarness,
  BreadcrumbHarness,
  ButtonHarness,
  Harness,
  InputHarness,
  ItemHarness,
  PageHarness,
  child,
} from '@ember-joinery/test-support'

export const text = (element: Element | null) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The guide's example frame, with its width switcher. */
export class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The document of the frame at 375px, once it shows. */
  get phoneDocument(): Document | null | undefined {
    return this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')?.contentDocument
  }

  /** Shows the example at 375px, and waits for the category links in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneDocument?.querySelector('nav[aria-label="Categories"] a'))
    return this.phoneDocument!.body
  }
}

/** The help center, as a page object: the home screen and a category's page. */
export class HelpCenter extends AppShellHarness {
  @child(InputHarness) declare search: InputHarness
  @child(AccordionHarness) declare faq: AccordionHarness
  @child(PageHarness) declare page: PageHarness
  @child(BreadcrumbHarness) declare breadcrumb: BreadcrumbHarness

  /** The links in an element of the shell. */
  links(within: Element | null): HTMLElement[] {
    return [...(within?.querySelectorAll<HTMLElement>('a') ?? [])]
  }

  get title(): string {
    return text(this.main.querySelector('h1'))
  }

  /** The category cards: the items of the "Categories" navigation. */
  get categories(): ItemHarness[] {
    const nav = this.main.querySelector('nav[aria-label="Categories"]')
    return this.findAll(ItemHarness).filter(item => nav?.contains(item.element))
  }

  /** The live region that shows the results of the search. */
  get results(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-help-results]')!
  }

  /** The links of the articles on a category's page. */
  get pageArticles(): HTMLElement[] {
    return this.links(this.page.body)
  }

  /** The product name, at the start of the header. */
  get productName(): HTMLElement {
    return this.header.querySelector<HTMLElement>('[data-help-product]')!
  }

  get contact(): ButtonHarness {
    return new ButtonHarness({ within: this.header })
  }

  /** Removes `data-jn-material` from the element around the shell that has it. */
  dropMaterial(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }

  /** The titles in a list of articles: `popular` or `results`. */
  articles(list: 'popular' | 'results'): string[] {
    return this.links(this.main.querySelector(`[data-help-${list}]`)).map(text)
  }

  get back(): ButtonHarness {
    return new ButtonHarness({ name: 'back', within: this.main })
  }

  /** Whether the back button is in the page's nav. */
  get backInPageNav(): boolean {
    return this.page.nav.contains(this.back.element)
  }

  /** The height of the back button, in pixels. */
  get backHeight(): number {
    return this.back.element.getBoundingClientRect().height
  }

  async pick(category: string): Promise<void> {
    await this.categories.find(card => card.title === category)!.click()
  }
}
