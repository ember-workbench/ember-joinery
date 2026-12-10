import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  InputHarness,
  SplitViewHarness,
  TextareaHarness,
  ToggleHarness,
  ToolbarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null | undefined) => element?.textContent?.trim() ?? ''

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}

/** The shell, as a page object: the frame is its root. */
export class Shell extends AppShellHarness {
  @child(SplitViewHarness, 'mail') declare split: SplitViewHarness
  @child(InputHarness, 'search') declare search: InputHarness
  @child(ToggleHarness, 'unread') declare unread: ToggleHarness
  @child(ToolbarHarness) declare toolbar: ToolbarHarness
  @child(TextareaHarness, 'reply') declare reply: TextareaHarness

  /** The title of the mailbox: the shell's one `<h1>`. */
  get title(): string {
    return text(this.header.querySelector('h1'))
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The links of the first column: the folders, then the labels. */
  get mailboxes(): HTMLElement[] {
    return [...this.split.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  get mailboxTitles(): string[] {
    return this.mailboxes.map(link => text(link.querySelector('[data-title]')))
  }

  mailbox(title: string): HTMLElement {
    return this.mailboxes.find(link => text(link.querySelector('[data-title]')) === title)!
  }

  get list(): HTMLElement {
    return this.split.content.querySelector<HTMLElement>('[role="listbox"]')!
  }

  get options(): HTMLElement[] {
    return [...this.list.querySelectorAll<HTMLElement>('[role="option"]')]
  }

  /** The options that Tab stops on. */
  get tabStops(): HTMLElement[] {
    return this.options.filter(option => option.tabIndex === 0)
  }

  /** The height of the split view's back button now, or 0 without one. */
  get backButtonHeight(): number {
    return this.split.backButton?.getBoundingClientRect().height ?? 0
  }

  /** The subject of the selected message in the list. */
  get selected(): string {
    const option = this.options.find(option => option.getAttribute('aria-selected') === 'true')
    return text(option?.querySelector('[data-subject]'))
  }

  /** The subject of the message in the third column. */
  get subject(): string {
    return text(this.split.detail.querySelector('[data-subject]'))
  }

  /** The button that sends the reply. */
  get send(): ButtonHarness {
    return this.split.findAll(ButtonHarness).find(button => button.text === 'Send')!
  }

  /** The status line under the reply. */
  get replyStatus(): HTMLElement {
    return this.split.detail.querySelector<HTMLElement>('[role="status"]')!
  }
}
