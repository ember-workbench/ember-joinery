import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/**
 * The error class that a harness throws when its element is not there. `locate()` reads a
 * missing element as absent only for this class, and test-support does not export it.
 */
function missing(message: string): Error {
  try {
    // A harness with nothing to find in an empty element throws the class.
    void new Harness({ within: document.createElement('div') }).element
  } catch (error) {
    const NotFound = (error as Error).constructor as new (message: string) => Error
    return new NotFound(message)
  }
  return new Error(message)
}

/**
 * A plain element in a test's own template, found by an attribute: `data-test-<id>` by default.
 * It gives a test of a primitive the harness readers (`attributeOf`, `classesOf`, `textOf`,
 * `isFocusedAt`, `styleOf`, `read`) and a `locate()` query for actions, so the test body does
 * not read the DOM.
 *
 *   await new FixtureHarness('target').attributeOf('element', 'aria-hidden').should.equal('true')
 *   await new FixtureHarness('save').locate().click()
 *   await FixtureHarness.byCase('outline').classesOf().should.include('jn-button')
 *
 * It looks in the whole document, so it also finds an element in a portal or the top layer.
 */
export class FixtureHarness extends Harness {
  readonly #selector: string
  readonly #at: number

  /**
   * @param id the `<id>` of `data-test-<id>` on the element.
   * @param index which match, counting from 0, when several elements have the attribute.
   */
  constructor(id: string, index = 0) {
    super()
    this.#selector = id.startsWith('[') ? id : `[data-test-${id}]`
    this.#at = index
  }

  /** The element with `data-case="<kind>"`: a case in a test that renders several. */
  static byCase(kind: string, index = 0): FixtureHarness {
    return new FixtureHarness(`[data-case="${kind}"]`, index)
  }

  /** The element with the id `id`, for a test of a primitive that works with ids. */
  static byId(id: string): FixtureHarness {
    return new FixtureHarness(`[id="${id}"]`)
  }

  /** Every element that matches, in document order. */
  get elements(): HTMLElement[] {
    return [...document.querySelectorAll<HTMLElement>(this.#selector)]
  }

  override get element(): HTMLElement {
    const element = this.elements[this.#at]
    if (!element) throw missing(`Joinery harness: no ${this} found`)
    return element
  }

  override get exists(): boolean {
    return this.elements[this.#at] !== undefined
  }

  /** How many elements match. */
  get count(): number {
    return this.elements.length
  }

  override toString(): string {
    return `${this.#selector}${this.#at > 0 ? ` #${this.#at + 1}` : ''}`
  }
}

/**
 * The test's root element, the element that `render()` and `visit()` fill. Its readers read
 * the whole rendered test.
 *
 *   await new RootHarness().textOf().should.include('Saved')
 */
export class RootHarness extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  override get exists(): boolean {
    return true
  }

  override toString(): string {
    return 'the test root'
  }
}
