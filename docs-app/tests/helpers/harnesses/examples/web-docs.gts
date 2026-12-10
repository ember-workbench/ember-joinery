import { click, render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  CollapsibleHarness,
  CommandDialogHarness,
  SelectHarness,
  SheetHarness,
  child,
} from '@ember-joinery/test-support'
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
  return new GuideFrame().phoneBody('[data-jn-app-shell-main] h1')
}

/** The documentation site, as a page object. */
export class Docs extends AppShellHarness {
  @child(SelectHarness) declare version: SelectHarness
  @child(CommandDialogHarness) declare search: CommandDialogHarness
  @child(SheetHarness) declare drawer: SheetHarness

  /** The links in an element of the shell. */
  links(within: Element): HTMLAnchorElement[] {
    return [...within.querySelectorAll<HTMLAnchorElement>('a')]
  }

  /** The text of each link of the section tree. */
  get treeLinks(): string[] {
    return this.links(this.sidebar).map(text)
  }

  /** The section tree in the phone's sheet. */
  get drawerTree(): HTMLElement {
    return this.drawer.content!.querySelector<HTMLElement>('nav[aria-label="Documentation"]')!
  }

  /** The headings of the article. */
  get headings(): string[] {
    return [...this.main.querySelectorAll('article h2')].map(text)
  }

  /** The text of each link of the table of contents. */
  get contents(): string[] {
    return this.links(this.aside).map(text)
  }

  /** The links to the previous and the next page, under the article. */
  get pager(): HTMLAnchorElement[] {
    return this.links(this.main.querySelector('nav[aria-label="Pages"]')!)
  }

  /** The text of each link of the pager, in order. */
  get pagerTexts(): string[] {
    return this.pager.map(text)
  }

  /** Removes `data-jn-material` from the element around the shell that has it. */
  dropMaterial(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }

  get title(): string {
    return text(this.main.querySelector('h1'))
  }

  /** The groups of the section tree. */
  get groups(): CollapsibleHarness[] {
    return new Array(3)
      .fill(0)
      .map((_, index) => new CollapsibleHarness({ within: this.sidebar, index }))
  }

  get current(): string {
    return text(this.sidebar.querySelector('[aria-current="page"]'))
  }

  /** The heading that the table of contents marks. */
  get currentHeading(): string {
    return text(this.aside.querySelector('[aria-current="location"]'))
  }

  button(name: string): ButtonHarness {
    return new ButtonHarness({ name, within: this })
  }

  async pick(label: string, within: Element = this.sidebar): Promise<void> {
    await click(this.links(within).find(link => text(link) === label)!)
  }
}
