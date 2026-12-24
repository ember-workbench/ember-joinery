import { click, render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  PageHarness,
  SidebarHarness,
  TabBarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The recipe app, as a page object: its navigation (tabs or a sidebar) and its screen. */
export class Larder extends AppShellHarness {
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(SidebarHarness) declare nav: SidebarHarness
  @child(PageHarness) declare page: PageHarness
  @child(ButtonHarness, 'show-sidebar') declare showSidebar: ButtonHarness
  @child(ButtonHarness, 'show-tab-bar') declare showTabBar: ButtonHarness

  get links(): HTMLAnchorElement[] {
    return [...this.main.querySelectorAll<HTMLAnchorElement>('a[data-recipe]')]
  }

  /** The name of each recipe in the list, in order. */
  get recipes(): string[] {
    return this.links.map(link => link.dataset['recipe']!)
  }

  async open(name: string): Promise<void> {
    await click(this.links.find(link => link.dataset['recipe'] === name)!)
  }

  /** Whether the content is taller than its box, so that it scrolls. */
  get mainScrolls(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }

  /** The element around the sidebar button, which is the material. */
  get sidebarButtonWrapper(): HTMLElement {
    return this.showSidebar.element.parentElement!
  }

  /** The height of an element on the page. */
  heightOf(element: Element): number {
    return element.getBoundingClientRect().height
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
  return new GuideFrame().phoneBody('[data-jn-app-shell-footer]')
}
