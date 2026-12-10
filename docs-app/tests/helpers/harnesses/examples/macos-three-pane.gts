import { click, focus, render, triggerKeyEvent } from '@ember/test-helpers'
import {
  ButtonHarness,
  InputHarness,
  SplitViewHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null | undefined) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the window is its root. */
export class Shell extends WindowFrameHarness {
  @child(TitleBarHarness) declare bar: TitleBarHarness
  @child(ToolbarHarness) declare toolbar: ToolbarHarness
  @child(SplitViewHarness) declare view: SplitViewHarness

  /** The links of the mailboxes, in order. */
  get links(): HTMLElement[] {
    return [...this.view.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  /** The text of each mailbox link, in order. */
  get linkTexts(): string[] {
    return this.links.map(text)
  }

  link(name: string): HTMLElement {
    return this.links.find(link => text(link) === name)!
  }

  /** Opens a mailbox with its link. */
  async openMailbox(name: string): Promise<void> {
    await click(this.link(name))
  }

  /** The list of messages: a listbox. */
  get list(): HTMLElement {
    return this.view.content.querySelector<HTMLElement>('[role="listbox"]')!
  }

  get options(): HTMLElement[] {
    return [...this.list.querySelectorAll<HTMLElement>('[role="option"]')]
  }

  /** The text of each option in the list, in order. */
  get optionTexts(): string[] {
    return this.options.map(text)
  }

  /** The subject of each message in the list, in order. */
  get subjects(): string[] {
    return this.options.map(option => text(option.querySelector('[data-subject]')))
  }

  /** The option of the selected message. */
  get selectedOption(): HTMLElement | null {
    return this.list.querySelector<HTMLElement>('[aria-selected="true"]')
  }

  /** The subject of the selected message. */
  get selected(): string {
    return text(this.selectedOption?.querySelector('[data-subject]'))
  }

  /** The option that the list says is active, by its `aria-activedescendant`. */
  get activeDescendant(): string | null {
    return this.list.getAttribute('aria-activedescendant')
  }

  /** Moves focus to the list. */
  async focusList(): Promise<void> {
    await focus(this.list)
  }

  /** Presses a key in the list. */
  async pressInList(key: 'ArrowDown' | 'ArrowUp' | 'Home' | 'End'): Promise<void> {
    await triggerKeyEvent(this.list, 'keydown', key)
  }

  /** Selects a message with a click on its option. */
  async pick(index: number): Promise<void> {
    await click(this.options[index]!)
  }

  /** The subject of the message that the detail shows. */
  get subject(): string {
    return text(this.view.detail.querySelector('h2'))
  }

  /** The search field of the title bar. */
  get search(): InputHarness {
    return new InputHarness({ within: this.bar.trailing! })
  }

  /** An action of the toolbar, by its name. */
  tool(label: string): ButtonHarness {
    return this.toolbar.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The back button of the column that a phone shows. Each column after the first has one. */
  get back(): ButtonHarness {
    return this.view
      .findAll(ButtonHarness)
      .find(
        button =>
          button.element.hasAttribute('data-jn-split-view-back') &&
          button.element.getClientRects().length > 0,
      )!
  }

  /** The height of the back button, which grows in a transition. */
  get backHeight(): number {
    return this.back.element.getBoundingClientRect().height
  }

  /** The button in the title bar that hides and shows the mailboxes. */
  get sidebarButton(): ButtonHarness {
    return new ButtonHarness({ within: this.bar.leading! })
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}
