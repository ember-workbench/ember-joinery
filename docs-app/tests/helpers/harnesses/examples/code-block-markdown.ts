import { MessageHarness } from '@ember-joinery/test-support'

/** A message, with the paragraphs of its Markdown. */
export class ChatMessage extends MessageHarness {
  /** Each paragraph in the message's content. */
  get paragraphs(): HTMLElement[] {
    return [...this.content.querySelectorAll('p')]
  }

  /** The text of each inline code in `paragraph`. */
  codeIn(paragraph: Element): (string | null)[] {
    return [...paragraph.querySelectorAll('code')].map(code => code.textContent)
  }
}
