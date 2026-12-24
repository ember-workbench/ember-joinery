import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'

/** The code block, with the article around it and its neighbours. */
export class ArticleCodeBlock extends CodeBlockHarness {
  get article(): HTMLElement {
    return this.element.parentElement!
  }

  get heading(): HTMLElement | null {
    return this.article.querySelector('h3')
  }

  get before(): Element | null {
    return this.element.previousElementSibling
  }

  get after(): Element | null {
    return this.element.nextElementSibling
  }
}
