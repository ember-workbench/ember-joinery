import { isFunction, isString } from '@sindresorhus/is'
import { getRootElement } from '@ember/test-helpers'
import {
  ComponentHarness,
  Harness as HarnessedHost,
  createQuery,
  testId,
  type ScopedHarness,
  type ScopedHarnessConstructor,
  type EnvConfig,
  type Query,
  type Selector,
} from '@harnessed-ts/core'
import { EmberQuery, ember } from '@harnessed-ts/ember'
import { attributes, selectors } from './selectors.ts'
import {
  HarnessError,
  NotFoundError,
  componentOf,
  describeElement,
  findWithin,
  type Scope,
} from './-private/tree.ts'

/** Which instance of a component a harness drives. */
export interface HarnessOptions {
  /** The component's `@name`, rendered as `data-test-jn-name`. Default: the class's `static named`. */
  name?: string
  /** Which match to drive when several match, counting from 0. Default: 0, the first. */
  index?: number
  /**
   * Where to look: a harness (its component, and every part it owns wherever that is
   * rendered) or an element. Default: the test's root element.
   */
  within?: Harness | Element
}

/** How `@child`, `child()`, `find()` and `findAll()` pick an instance: a name or options. */
export type ChildOptions = string | Pick<HarnessOptions, 'name' | 'index'>

/** A harness class, as `@child`, `find()` and `findAll()` take it. */
export type HarnessClass<T extends Harness = Harness> = (new (
  options?: string | HarnessOptions,
) => T) &
  Pick<typeof Harness, 'component' | 'named'>

function normalize(options: string | HarnessOptions | undefined): HarnessOptions {
  return isString(options) ? { name: options } : (options ?? {})
}

/** The keys of `T` whose value is an element, or `null` when the element is not there. */
export type ElementKey<T> = {
  [K in keyof T]: T[K] extends Element | null | undefined ? K : never
}[keyof T]

/**
 * Which element a reader such as `textOf()` reads: the name of an element getter (`'trigger'`,
 * `'element'` for the root), or an element that a harness method gave (`cell(0, 'Amount')`).
 */
export type ElementRef<T> = ElementKey<T> | Element | null

/** What `read(key)` resolves to: a getter's value, or what a method returns. */
export type ReadValue<T, K extends keyof T> = T[K] extends (...args: never[]) => infer R
  ? Awaited<R>
  : T[K]

/** The arguments `read(key, ...args)` passes to a method. A getter takes none. */
export type ReadArgs<T, K extends keyof T> = T[K] extends (...args: infer A) => unknown ? A : []

/**
 * A Harnessed query on one element that a harness finds: its root, or one of its parts. It
 * resolves the element on every read, so it stays valid across re-renders.
 */
class ElementQuery extends EmberQuery {
  readonly #resolve: () => Element | null

  constructor(resolve: () => Element | null, description: string) {
    super(undefined, [], testId(description))
    this.#resolve = resolve
  }

  protected override clone(): Query {
    return new ElementQuery(
      this.#resolve,
      String(this.selector.type === 'testId' ? this.selector.testId : ''),
    )
  }

  protected override element(): Promise<HTMLElement> {
    const element = this.#resolve()
    if (!element) throw new NotFoundError(`no ${describeSelector(this.selector)} found`)
    return Promise.resolve(element as HTMLElement)
  }

  override async count(): Promise<number> {
    return this.#resolve() ? 1 : 0
  }

  override async all(): Promise<Query[]> {
    return this.#resolve() ? [this] : []
  }
}

function describeSelector(selector: Selector): string {
  return selector.type === 'testId' ? String(selector.testId) : selector.type
}

/** Collapses white space, as a person reads the text. */
function textOf(element: Element): string {
  return (element.textContent ?? '').replace(/\s+/g, ' ').trim()
}

/**
 * The Harnessed base class, typed without the members that Joinery declares again below, and
 * without `count`, `map` and `filter`: some Joinery harnesses already use those names with
 * another meaning (`AvatarGroupHarness.count`, `ToasterHarness.count`,
 * `DataTableHarness.filter`), and they keep them. At run time every member is there, and
 * Joinery's `all()` and `isAbsent()` replace the ones that count instances.
 */
type HarnessedMembers = Omit<
  ComponentHarness,
  'count' | 'map' | 'filter' | 'nth' | 'first' | 'last' | 'all' | 'each' | 'isAbsent' | 'self'
>
const HarnessBase = ComponentHarness as unknown as abstract new (
  env: EnvConfig,
  parentScope?: readonly Selector[],
) => HarnessedMembers

function kinds(component: string | readonly string[] | undefined): readonly string[] {
  return isString(component) ? [component] : (component ?? [])
}

/**
 * The base of every Joinery harness. A harness drives one instance of a component: it finds the
 * instance's root by `data-test-jn` (and `data-test-jn-name`, when given a name) every time you
 * read it, so one harness stays valid across re-renders, and it reaches the component's parts
 * through `data-test-jn-part`, following `data-test-jn-owner` into the top layer and portals.
 *
 *   class DisclosureHarness extends Harness {
 *     static component = 'disclosure' // the data-test-jn value it drives
 *     get trigger() { return this.part('trigger') }
 *     get isOpen() { return this.trigger.getAttribute('aria-expanded') === 'true' }
 *     async toggle() { await click(this.trigger) }
 *   }
 *
 *   new DisclosureHarness()            // the first disclosure in the test
 *   new DisclosureHarness('faq')       // <Disclosure @name="faq">
 *   new DisclosureHarness({ name: 'faq', within: card, index: 1 })
 *
 * Page objects extend a harness and declare the components inside it with `@child`.
 */
export class Harness extends HarnessBase {
  /**
   * The `data-test-jn` value of the component this harness drives, or several values when it
   * drives more than one. A harness pointed at another component fails with a message that
   * says so. Leave it unset to drive any component.
   */
  static component?: string | readonly string[]

  /** The `@name` this class finds when it isn't given one, as in `static named = 'edit-profile'`. */
  static named?: string

  readonly #name: string | undefined
  readonly #index: number
  readonly #within: Harness | Element | undefined
  readonly #children = new Map<HarnessClass<Harness>, Map<string, Harness>>()

  /**
   * @param options the component's `@name`, or the name, index and scope to find it by. With
   *   neither, the first instance of the component in the test.
   */
  constructor(options?: string | HarnessOptions) {
    // Harnessed queries (`elementBy`, `@ByRole`, child harnesses) start at this component's
    // root, read again for each query. When the component is not there, they find nothing.
    super(ember(), [])
    Object.defineProperty(this._env, 'root', {
      enumerable: true,
      get: () => (this.exists ? this.element : document.createElement('div')),
    })
    const { name, index = 0, within } = normalize(options)
    this.#name = name ?? (this.constructor as typeof Harness).named
    this.#index = index
    this.#within = within
    // The env's root is the host already, so a query scope starts empty.
    this._scope = []
  }

  /**
   * Every instance of this component in the test, one harness each, in document order. Each
   * finds its instance by position, live, like any harness.
   *
   *   const [first, second] = ButtonHarness.findAll()
   */
  static findAll<T extends Harness>(this: HarnessClass<T>, options?: ChildOptions): T[] {
    const name = normalize(options).name
    const count = new this({ name }).#matches().length
    return Array.from({ length: count }, (_, index) => new this({ name, index }))
  }

  /** The component's root element, looked up on every read. Throws when it isn't rendered. */
  get element(): HTMLElement {
    const matches = this.#matches()
    const element = matches[this.#index]
    if (!element) {
      const count = matches.length
      throw new NotFoundError(`no ${this} found${count ? ` (there are only ${count})` : ''}`)
    }
    return element as HTMLElement
  }

  /** Whether the component is rendered now. Unlike `element`, it doesn't throw. */
  get exists(): boolean {
    try {
      return Boolean(this.element)
    } catch (error) {
      if (error instanceof NotFoundError) return false
      throw error
    }
  }

  /**
   * This component's parts named `part`, in document order: the elements with
   * `data-test-jn-part="<part>"` that belong to this instance, whether they are inside its
   * root or owned by it (`data-test-jn-owner`) and rendered elsewhere. Parts of a component
   * nested inside this one belong to that component and aren't included.
   */
  parts<E extends Element = HTMLElement>(part: string): E[] {
    const root = this.element
    return findWithin(root, selectors.part(part)).filter(
      element => componentOf(element) === root,
    ) as E[]
  }

  /**
   * One part of this component: the first part named `part`, or, given a value, the one whose
   * `data-test-jn-value` is that value. Throws when there is none.
   */
  part<E extends Element = HTMLElement>(part: string, value?: string): E {
    const element = this.queryPart<E>(part, value)
    if (!element) {
      const which = value === undefined ? `"${part}" part` : `"${part}" part "${value}"`
      throw new NotFoundError(`no ${which} found in ${this}`)
    }
    return element
  }

  /** Like `part()`, but returns `null` when there is no such part. */
  queryPart<E extends Element = HTMLElement>(part: string, value?: string): E | null {
    const parts = this.parts<E>(part)
    if (value === undefined) return parts[0] ?? null
    return parts.find(element => element.getAttribute(attributes.value) === value) ?? null
  }

  /** The `data-test-jn-value` of each of this component's parts named `part`, in order. */
  values(part: string): string[] {
    return this.parts(part)
      .map(element => element.getAttribute(attributes.value))
      .filter((value): value is string => value !== null)
  }

  /**
   * The harness for a component inside this one, created on first use and kept: the same
   * name and class always give back the same object. `@child` declarations use this.
   */
  child<T extends Harness>(Type: HarnessClass<T>, options?: ChildOptions): T {
    const { name, index } = normalize(options)
    let byKey = this.#children.get(Type)
    if (!byKey) this.#children.set(Type, (byKey = new Map()))
    const key = `${index ?? 0}:${name ?? ''}`
    let harness = byKey.get(key)
    if (!harness) byKey.set(key, (harness = new Type({ name, index, within: this })))
    return harness as T
  }

  /** A one-off harness for a component inside this one. Each call makes a new harness. */
  find<T extends Harness>(Type: HarnessClass<T>, options?: ChildOptions): T {
    return new Type({ ...normalize(options), within: this })
  }

  /** A harness for every instance of a component inside this one, in document order. */
  findAll<T extends Harness>(Type: HarnessClass<T>, options?: ChildOptions): T[] {
    const name = normalize(options).name
    const count = new Type({ name, within: this }).#matches().length
    return Array.from({ length: count }, (_, index) => new Type({ name, index, within: this }))
  }

  /** A Harnessed query on this component's root: `await dialog.should.be.absent()`. */
  get self(): Query {
    return new ElementQuery(() => (this.exists ? this.element : null), String(this))
  }

  /** Whether this instance is not rendered. */
  async isAbsent(): Promise<boolean> {
    return !this.exists
  }

  /** The same harness, for the instance at `index`. */
  nth(index: number): this {
    const Type = this.constructor as new (options: HarnessOptions) => this
    return new Type({ name: this.#name, index, within: this.#within })
  }

  /** The first instance. */
  first(): this {
    return this.nth(0)
  }

  /** The last instance. Throws when there is none. */
  async last(): Promise<this> {
    const count = this.#matches().length
    if (!count) throw new NotFoundError(`no ${this} found`)
    return this.nth(count - 1)
  }

  /** One harness for each instance in scope, in document order. */
  async all(): Promise<this[]> {
    return Array.from({ length: this.#matches().length }, (_, index) => this.nth(index))
  }

  /** Calls `fn` with each instance, one after the other. */
  async each(fn: (harness: this, index: number) => Promise<void>): Promise<void> {
    for (const [index, harness] of (await this.all()).entries()) await fn(harness, index)
  }

  /** A Harnessed query for `selector`, inside this component. */
  protected elementBy(selector: Selector): Query {
    return createQuery(this._env, this._scope, selector)
  }

  /** A Harnessed harness for a component inside this one. */
  protected childHarness<T extends ScopedHarness>(Type: ScopedHarnessConstructor<T>): T {
    return new Type(this._env, this._scope)
  }

  /**
   * A getter's value, or what a method returns, as a promise: the form a `should` assertion
   * reads. The method gets `args`.
   *
   *   await dialog.read('label').should.equal('Edit profile')
   *   await accordion.read('title', 'item-1').should.equal('Is it accessible?')
   */
  async read<K extends keyof this>(
    key: K,
    ...args: ReadArgs<this, K>
  ): Promise<ReadValue<this, K>> {
    const value = this[key]
    return (isFunction(value) ? await value.apply(this, args) : value) as ReadValue<this, K>
  }

  /** The element at `key` (a getter such as `trigger`), or the root when there is no key. */
  #elementAt(key?: ElementRef<this>): Element | null {
    if (key === undefined) return this.element
    if (key === null || key instanceof Element) return key
    return (this[key] as Element | null | undefined) ?? null
  }

  /**
   * A Harnessed query on the element at `key`, or on the root: for `should.be.absent()` and
   * `should.readAs()`, and for any `Query` action.
   *
   *   await dialog.locate('content').should.be.absent()
   */
  locate(key?: ElementRef<this>): Query {
    return new ElementQuery(
      () => {
        try {
          return this.#elementAt(key)
        } catch (error) {
          if (error instanceof NotFoundError) return null
          throw error
        }
      },
      key === undefined ? String(this) : `${String(key)} of ${this}`,
    )
  }

  /** The text of the element at `key` (or of the root), with its white space collapsed. */
  async textOf(key?: ElementRef<this>): Promise<string> {
    return textOf(this.#required(key))
  }

  /** An attribute of the element at `key` (`'element'` for the root), or `null` when it is not set. */
  async attributeOf(key: ElementRef<this>, name: string): Promise<string | null> {
    return this.#required(key).getAttribute(name)
  }

  /** The classes of the element at `key` (or of the root), in order. */
  async classesOf(key?: ElementRef<this>): Promise<string[]> {
    return [...this.#required(key).classList]
  }

  /** The tag name of the element at `key` (or of the root), in lower case. */
  async tagNameOf(key?: ElementRef<this>): Promise<string> {
    return this.#required(key).localName
  }

  /** Whether the element at `key` (or the root) has focus. */
  async isFocusedAt(key?: ElementRef<this>): Promise<boolean> {
    const element = this.#elementAt(key)
    return Boolean(element && element === element.ownerDocument.activeElement)
  }

  /**
   * A computed style of the element at `key` (`'element'` for the root), by its CSS name, as in
   * `styleOf('trigger', 'background-color')`. Give `pseudo` for `'::before'` or `'::after'`.
   */
  async styleOf(key: ElementRef<this>, property: string, pseudo?: string): Promise<string> {
    const element = this.#required(key)
    return element.ownerDocument
      .defaultView!.getComputedStyle(element, pseudo)
      .getPropertyValue(property)
  }

  /** Where the element at `key` (or the root) is on the page, as `getBoundingClientRect()` gives it. */
  async boxOf(key?: ElementRef<this>): Promise<DOMRect> {
    return this.#required(key).getBoundingClientRect()
  }

  #required(key?: ElementRef<this>): Element {
    const element = this.#elementAt(key)
    if (!element) throw new NotFoundError(`no ${String(key)} found in ${this}`)
    return element
  }

  /** What this harness drives, as error messages put it: `dialog "edit-profile" in card`. */
  toString(): string {
    const component = kinds((this.constructor as typeof Harness).component)
    let description = component.length ? component.join(' or ') : 'component'
    if (this.#name !== undefined) description += ` "${this.#name}"`
    if (this.#index > 0) description += ` #${this.#index + 1}`
    const within = this.#within
    if (within instanceof Harness) description += ` in ${within}`
    else if (within) description += ` in ${describeElement(within)}`
    return description
  }

  /** Where this harness looks: its parent's root, the element it was given, or the test root. */
  #scope(): Scope {
    const within = this.#within
    if (within instanceof Harness) return within.element
    return within ?? getRootElement()
  }

  /** The roots in scope that this harness could drive, in document order. */
  #matches(): Element[] {
    const scope = this.#scope()
    const component = kinds((this.constructor as typeof Harness).component)
    const drives = (element: Element) =>
      !component.length || component.includes(element.getAttribute(attributes.component)!)

    if (this.#name === undefined) {
      const selector = component.length
        ? component.map(kind => selectors.component(kind)).join(', ')
        : selectors.component()
      return findWithin(scope, selector)
    }

    const named = findWithin(scope, selectors.component(undefined, this.#name))
    const matches = named.filter(drives)
    const [other] = named
    if (!matches.length && other) {
      throw new HarnessError(
        `the component named "${this.#name}" is a "${other.getAttribute(attributes.component)}"; ` +
          `this harness drives ${component.map(kind => `"${kind}"`).join(' or ')}`,
      )
    }
    return matches
  }
}

// Harnessed needs a host for every harness class. A Joinery harness finds its root by
// `data-test-jn` itself (see `self`), so this host only names it.
HarnessedHost({ host: testId('data-test-jn') })(Harness, {} as ClassDecoratorContext)
