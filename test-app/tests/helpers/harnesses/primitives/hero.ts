import { Harness, HeroHarness } from '@ember-joinery/test-support'

/** The test's own `page` component: the owner of the parts that a test puts in a Hero. */
export class PageHarness extends Harness {
  static override component = 'page'
}

/** The Hero in an element that is not in the document, where a harness does not look. */
export class DetachedHero extends HeroHarness {
  readonly #container: Element

  /** @param container the element that holds the Hero and nothing else. */
  constructor(container: Element) {
    super()
    this.#container = container
  }

  /** The Hero is the one element in its container. */
  override get element(): HTMLElement {
    return this.#container.firstElementChild as HTMLElement
  }
}
