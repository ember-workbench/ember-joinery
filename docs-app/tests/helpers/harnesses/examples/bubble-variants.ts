import { BubbleHarness } from '@ember-joinery/test-support'

/** A bubble, with its width in the thread and its Markdown. */
export class ThreadBubble extends BubbleHarness {
  /** The bubble's width. */
  get width(): number {
    return this.element.offsetWidth
  }

  /** The width of the thread around the bubble. */
  get threadWidth(): number {
    return this.element.parentElement!.clientWidth
  }

  /** Each paragraph in the bubble's content. */
  get paragraphs(): HTMLElement[] {
    return [...this.content.querySelectorAll('p')]
  }

  /** The first inline code in the content. */
  get code(): HTMLElement | null {
    return this.content.querySelector('code')
  }

  /** The first span in the content: the bold text. */
  get bold(): HTMLElement | null {
    return this.content.querySelector('span')
  }
}
