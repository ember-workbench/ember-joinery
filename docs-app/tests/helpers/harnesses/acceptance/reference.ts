import { getRootElement, waitFor, waitUntil } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

const moduleOf = (id: string) => `[data-test-api-module="${id}"]`
const exportOf = (name: string) => `[data-test-api-export="${name}"]`

/** What an opened export shows once its docs render. */
const RENDERED = {
  arguments: '.typedoc__component-signature__arg',
  members: '.typedoc__declaration-children',
  declaration: '.typedoc__declaration',
} as const

/** A Reference page: its modules and their exports. */
export class ReferenceHarness extends Harness {
  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  #first(selector: string, within: Element = this.element): HTMLElement | null {
    return within.querySelector<HTMLElement>(selector)
  }

  #texts(selector: string, within: Element = this.element): (string | undefined)[] {
    return [...within.querySelectorAll(selector)].map(element => element.textContent?.trim())
  }

  /** The line that counts the modules of the page. */
  get moduleCount(): HTMLElement | null {
    return this.#first('[data-test-api-count]')
  }

  /** The id of each module on the page, in order. */
  get moduleIds(): (string | null)[] {
    return [...this.element.querySelectorAll('[data-test-api-module]')].map(element =>
      element.getAttribute('data-test-api-module'),
    )
  }

  /** A module of the reference, by its id. */
  module(id: string): HTMLElement | null {
    return this.#first(moduleOf(id))
  }

  /** The summary line of a module, which opens it. */
  summaryOf(id: string): HTMLElement | null {
    return this.#first(`${moduleOf(id)} summary`)
  }

  /** The import line of an open module. */
  importLineOf(id: string): HTMLElement | null {
    return this.#first(`${moduleOf(id)} pre.api-import`)
  }

  /** The text of each token that Shiki made of a module's import line. */
  importTokensOf(id: string): (string | undefined)[] {
    return this.#texts(`${moduleOf(id)} pre.api-import .line > span`)
  }

  /** An export of a module, by its name. */
  exportIn(id: string, name: string): HTMLElement | null {
    return this.#first(`${moduleOf(id)} ${exportOf(name)}`)
  }

  /** The first export on the page with this name. */
  exportNamed(name: string): HTMLElement | null {
    return this.#first(exportOf(name))
  }

  /** The kind an export shows, such as `component`. */
  kindOf(declaration: Element): HTMLElement | null {
    return this.#first('[data-test-api-kind]', declaration)
  }

  /** The names of a component's arguments. */
  argumentsOf(declaration: Element): (string | undefined)[] {
    return this.#texts('.typedoc__component-signature__arg .typedoc__name', declaration)
  }

  /** The code example in an export's doc comment. */
  commentCodeOf(declaration: Element): HTMLElement | null {
    return this.#first('.typedoc-rendered-comment pre', declaration)
  }

  /** The line that names the class an export extends. */
  extendsOf(declaration: Element): HTMLElement | null {
    return this.#first('.api-extends', declaration)
  }

  /** The names of a class's own members. */
  membersOf(declaration: Element): (string | undefined)[] {
    return this.#texts(
      '.typedoc__declaration-children > li > .typedoc__declaration > .typedoc__declaration-name',
      declaration,
    )
  }

  /** Waits for the page to render its modules. */
  async waitForModules(): Promise<void> {
    await waitFor('[data-test-api-module]', { timeout: 20000 })
  }

  /** Opens a module, and waits for one of its exports to show what `part` names. */
  async open(id: string, name: string, part: keyof typeof RENDERED): Promise<void> {
    await this.locate(this.summaryOf(id)).click()
    await waitFor(`${moduleOf(id)} ${exportOf(name)} ${RENDERED[part]}`, { timeout: 20000 })
  }

  /** Waits for an export's doc comment to render its code example. */
  async waitForCommentCode(declaration: Element): Promise<void> {
    await waitUntil(() => this.commentCodeOf(declaration), { timeout: 10000 })
  }
}
