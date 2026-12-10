import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'

/** A code block, with the inner elements that the test reads. */
export class Block extends CodeBlockHarness {
  /** The `<code>` element in the content. */
  get codeElement(): HTMLElement | null {
    return this.content.querySelector('code')
  }

  /** The icon of the copy button. */
  get copyIcon(): SVGElement | null {
    return this.copyButton?.querySelector('svg') ?? null
  }

  /** The first highlighted token in the content. */
  get token(): HTMLElement | null {
    return this.content.querySelector('.jn-code-block-token')
  }

  /** The text part of a line, without its number or marker. */
  lineContent(line: Element): HTMLElement | null {
    return line.querySelector('[data-slot="code-block-line-content"]')
  }
}
