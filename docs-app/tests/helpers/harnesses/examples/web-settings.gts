import { click, render } from '@ember/test-helpers'
import { AppShellHarness, PageHarness, child } from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-app-shell-sidebar] a')
}

/** The shell, as a page object: its sub-navigation and the page it shows. */
export class Settings extends AppShellHarness {
  @child(PageHarness) declare page: PageHarness

  get links(): HTMLAnchorElement[] {
    return [...this.sidebar.querySelectorAll('a')]
  }

  /** The text of each link in the sub-navigation. */
  get linkLabels(): string[] {
    return this.links.map(text)
  }

  get current(): string {
    return text(this.sidebar.querySelector('[aria-current="page"]'))
  }

  /** The titles of the annotated sections on the page. */
  get sections(): string[] {
    return [...this.page.body.querySelectorAll('section h2')].map(text)
  }

  async pick(label: string): Promise<void> {
    await click(this.links.find(link => text(link) === label)!)
  }

  /** Takes away the glass that the test's wrapper asks for. */
  removeGlass(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}
