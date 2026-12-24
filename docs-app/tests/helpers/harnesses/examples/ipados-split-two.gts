import { click, render } from '@ember/test-helpers'
import { NavigationBarHarness, SplitViewHarness, child } from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The plant library, as a page object: the collections in the sidebar and the plants. */
export class Greenhouse extends SplitViewHarness {
  @child(NavigationBarHarness, 'collections') declare sidebarBar: NavigationBarHarness
  @child(NavigationBarHarness, 'plants') declare detailBar: NavigationBarHarness

  get links(): HTMLAnchorElement[] {
    return [...this.element.querySelectorAll<HTMLAnchorElement>('a[data-collection]')]
  }

  /** The name of each collection, in order. */
  get collections(): string[] {
    return this.links.map(link => link.dataset['collection']!)
  }

  get groups(): string[] {
    return [...this.element.querySelectorAll('nav h3')].map(text)
  }

  /** The collection that is marked as the current page. */
  get current(): string | null {
    const link = this.links.find(candidate => candidate.getAttribute('aria-current') === 'page')
    return link?.dataset['collection'] ?? null
  }

  async pick(name: string): Promise<void> {
    await click(this.links.find(link => link.dataset['collection'] === name)!)
  }

  /** The name of each plant in the detail, in order. */
  get plants(): string[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-plant]')].map(
      plant => plant.dataset['plant']!,
    )
  }

  /** Whether the plants are taller than the box that scrolls them. */
  get detailScrolls(): boolean {
    const scroller = this.detail.firstElementChild!
    return scroller.scrollHeight > scroller.clientHeight
  }

  /** The height of the back button, which grows in a transition. */
  get backHeight(): number {
    return this.backButton?.getBoundingClientRect().height ?? 0
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}
