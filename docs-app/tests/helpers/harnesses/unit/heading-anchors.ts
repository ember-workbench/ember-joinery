import { Harness } from '@ember-joinery/test-support'

/** An article of prose that is not in the document: its headings and their links. */
export class ProseHarness extends Harness {
  readonly #root: HTMLElement

  constructor() {
    super()
    this.#root = document.createElement('article')
    this.#root.innerHTML =
      '<h1>Title</h1><h2 id="setup">Setup</h2><p>…</p><h3 id="more">More</h3><h2>No id</h2>'
  }

  /** The article. */
  override get element(): HTMLElement {
    return this.#root
  }

  /** The article is always there. */
  override get exists(): boolean {
    return true
  }

  /** A heading of the article, by its id. */
  heading(id: string): HTMLElement | null {
    return this.#root.querySelector<HTMLElement>(`#${id}`)
  }

  /** The link that a heading has to itself. */
  anchorOf(id: string): HTMLElement | null {
    return this.#root.querySelector<HTMLElement>(`#${id} a.heading-anchor`)
  }

  /** Any link in a heading, by the heading's id. */
  linkIn(id: string): HTMLElement | null {
    return this.#root.querySelector<HTMLElement>(`#${id} a`)
  }

  /** Any link in the article's `<h1>`. */
  get titleLink(): HTMLElement | null {
    return this.#root.querySelector<HTMLElement>('h1 a')
  }

  /** How many heading links the article has. */
  get anchorCount(): number {
    return this.#root.querySelectorAll('a.heading-anchor').length
  }

  /** Adds an example to the article, with a heading of its own. */
  addExample(): void {
    this.#root.insertAdjacentHTML(
      'beforeend',
      '<figure class="example"><div><h2 id="typography">Typography</h2></div></figure>',
    )
  }
}
