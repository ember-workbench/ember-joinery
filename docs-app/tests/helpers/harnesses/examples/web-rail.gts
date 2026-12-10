import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  Harness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PageHarness,
  TabBarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'

/** The guide's example block: its width switcher, and the frame that it renders in. */
export class ExampleBlock extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at `width` once it shows `ready`, or `null` until then. */
  frameBody(width: number, ready: string): HTMLElement | null {
    const frame = this.element.querySelector<HTMLIFrameElement>(`iframe[width="${width}"]`)
    const body = frame?.contentDocument?.body
    return body?.querySelector(ready) ? body : null
  }

  /** Shows the example at `width`, and gives the body of its frame once it shows `ready`. */
  async showAt(width: number, ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector(`[data-test-example-width="${width}"]`)!)
    await waitUntil(() => this.frameBody(width, ready))
    return this.frameBody(width, ready)!
  }
}

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-test-jn="tab-bar"]')
}

/** The shell, as a page object: the frame is its root. */
export class Shell extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The items of the page. */
  get items(): ItemHarness[] {
    return this.page.findAll(ItemHarness)
  }

  /** The text of a link, without the count at its end. */
  label(link: Element): string {
    return link.querySelector('span')!.textContent!.trim()
  }

  /** The rail: the list of the apps. */
  get rail(): HTMLElement {
    return this.sidebar.querySelector<HTMLElement>('ul[aria-label="Apps"]')!
  }

  /** The first-tier links, in the rail. */
  get apps(): HTMLElement[] {
    return [...this.rail.querySelectorAll<HTMLElement>('a')]
  }

  /** The second-tier list: beside the rail, or the first screen of a phone's tab. */
  get viewList(): HTMLElement {
    const region = this.has('sidebar') ? this.sidebar : this.main
    return region.querySelector<HTMLElement>('ul:not([aria-label="Apps"])')!
  }

  get views(): HTMLElement[] {
    return [...this.viewList.querySelectorAll<HTMLElement>('a')]
  }

  get appLabels(): string[] {
    return this.apps.map(link => this.label(link))
  }

  get viewLabels(): string[] {
    return this.views.map(link => this.label(link))
  }

  link(links: HTMLElement[], text: string): HTMLElement {
    return links.find(link => this.label(link) === text)!
  }

  /** Whether the tab bar is inside the footer. */
  get tabBarInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }
}
