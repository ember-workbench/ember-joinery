import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  CardHarness,
  DropdownMenuHarness,
  ToolbarHarness,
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
  return new GuideFrame().phoneBody('[data-canvas-column]')
}

/** The workspace, as a page object: the board, its columns and the floating controls. */
export class Canvas extends AppShellHarness {
  @child(ToolbarHarness) declare tools: ToolbarHarness

  /** The title of the board: the shell's one `<h1>`. */
  get heading(): HTMLElement {
    return this.header.querySelector('h1')!
  }

  /** The region that scrolls. */
  get board(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[role="region"]')!
  }

  get columns(): HTMLElement[] {
    return [...this.board.querySelectorAll<HTMLElement>('[data-canvas-column]')]
  }

  get columnNames(): string[] {
    return this.columns.map(column => text(column.querySelector('h2 span')))
  }

  /** The titles of the cards in a column. */
  cards(column: string): string[] {
    const element = this.columns[this.columnNames.indexOf(column)]!
    return this.findAll(CardHarness)
      .filter(card => element.contains(card.element))
      .map(card => card.title)
  }

  /** The "Move to" menu of a card. */
  moveMenu(title: string): DropdownMenuHarness {
    return this.findAll(CardHarness)
      .find(card => card.title === title)!
      .find(DropdownMenuHarness)
  }

  /** Whether the cards overflow the board, down. */
  get boardScrollsDown(): boolean {
    return this.board.scrollHeight > this.board.clientHeight
  }

  /** Whether the columns overflow the board, sideways. */
  get boardScrollsSideways(): boolean {
    return this.board.scrollWidth > this.board.clientWidth
  }

  /** The height of the first tool. */
  get firstToolHeight(): number {
    return this.tools.controls[0]!.getBoundingClientRect().height
  }

  get zoom(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-canvas-zoom]')!
  }

  button(name: string): ButtonHarness {
    return new ButtonHarness({ name, within: this })
  }

  /** Takes away the glass that the test's wrapper asks for. */
  removeGlass(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}
