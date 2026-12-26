// The drill-down stack of the app shell: the pages of one section, the last on top. The app owns
// which pages there are (its router, or its own state) and renders them. This reads the pages
// from the document, moves a pushed page in and a popped page out, and keeps focus in step.
import Modifier from 'ember-modifier'
import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'
import { provided } from '../dom-context.gts'
import { ShellHost, afterRender, later, shellMoves, type ShellStackLike } from './host.ts'

/** A page of a stack, as the stack knows it. */
export interface ShellStackPage {
  /** Its title: the page over it names it in its Back control. */
  readonly title: string
  /** Goes back from this page: the app removes it (a transition to the route before). */
  back(): void
}

interface Entry {
  page: ShellStackPage
  element: HTMLElement
  /** Where it was scrolled to: an element that is not in the document has no scroll position. */
  scrollTop: number
  /** What had focus when it came: focus goes back there when it goes. */
  returnTo?: HTMLElement
}

/** How long a page that goes stays in the document: the time of its motion, and one frame. */
const POP_TIME = 320
/** How long it stays more, each time, while a motion still runs in the shell of the stack. */
const POP_WAIT = 100

const focus = (element: HTMLElement | null | undefined) => element?.focus({ preventScroll: true })
const headingOf = (entry: Entry | undefined) =>
  entry?.element.querySelector<HTMLElement>('[data-jn-shell-page-title]')

/**
 * The state of one `ShellStack`. The pages are those in the document, in order: a page that the
 * app renders after the others is on top. `sync()` runs after each render that adds or removes
 * a page, and compares the pages with those before:
 *
 * - One more: a push. The new page comes in from the right (`data-motion="push"`), and focus
 *   goes to its heading.
 * - Fewer: a pop. The page that was on top stays in the document for the time of its motion
 *   (`data-state="closed"`), and focus goes back to what opened the first page that went.
 * - The same number: a page took the place of another (a placeholder, then the content). No
 *   page moves.
 */
export class ShellStackState implements ShellStackLike {
  /** The pages, the last on top. Set after the render that changed them. */
  @tracked pages: readonly ShellStackPage[] = []
  /** The element of the page on top, or `undefined` before the first page. */
  @tracked top: HTMLElement | undefined
  /** Called to go to the first page, in place of a `back()` of each page over it. */
  onRoot: (() => void) | undefined

  #root: HTMLElement | undefined
  readonly #entries = new Map<Element, Entry>()
  #list: Entry[] = []
  #synced = false
  #pending = false

  get depth(): number {
    return Math.max(0, this.pages.length - 1)
  }

  get previousTitle(): string | undefined {
    return this.pages.at(-2)?.title
  }

  /** The title of the page under `page`, or `undefined` for the first page. */
  titleBefore(page: ShellStackPage): string | undefined {
    const at = this.pages.indexOf(page)
    return at > 0 ? this.pages[at - 1]?.title : undefined
  }

  /** Whether `page` is under another page. `false` before the stack knows the page. */
  covers(page: ShellStackPage): boolean {
    return this.pages.includes(page) && this.pages.at(-1) !== page
  }

  back = (): void => {
    if (this.depth > 0) this.#list.at(-1)?.page.back()
  }

  toRoot = (): void => {
    if (this.depth === 0) return
    if (this.onRoot) return this.onRoot()
    // The app removes one page for each `back()`, from the top.
    for (const entry of this.#list.slice(1).reverse()) entry.page.back()
  }

  /** @internal The element that holds the pages. */
  attach(root: HTMLElement): void {
    this.#root = root
  }

  /** @internal A page came into the document. */
  add(element: HTMLElement, page: ShellStackPage): () => void {
    const entry: Entry = { page, element, scrollTop: 0 }
    const scrolled = () => (entry.scrollTop = element.scrollTop)
    element.addEventListener('scroll', scrolled, { passive: true })
    this.#entries.set(element, entry)
    this.#changed()
    return () => {
      element.removeEventListener('scroll', scrolled)
      this.#entries.delete(element)
      this.#changed()
    }
  }

  /** One `sync()` after the render, for each page that it added or removed. */
  #changed(): void {
    if (this.#pending) return
    this.#pending = true
    afterRender(() => {
      this.#pending = false
      this.sync()
    })
  }

  /** Reads the pages from the document, and moves what came and what went. */
  sync(): void {
    const root = this.#root
    if (!root?.isConnected) return
    const was = this.#list
    const next = this.#read(root)
    // The pages of the first render are there from the start: nothing moves.
    const first = !this.#synced
    this.#synced = true
    if (first || next.length === was.length) return
    const top = next.at(-1)
    // The render that follows says the same. Focus needs it now: an inert page takes no focus.
    if (top) top.element.inert = false
    if (next.length > was.length) {
      if (top && !was.includes(top)) this.#push(root, top)
      return
    }
    this.#pop(root, was, next)
  }

  /** The page on top went: it moves out, and what opened it takes focus. */
  #pop(root: HTMLElement, was: readonly Entry[], next: readonly Entry[]): void {
    const gone = was.at(-1)
    if (gone && !next.includes(gone)) this.#leave(root, gone)
    const opener = was[next.length]?.returnTo
    focus(opener?.isConnected ? opener : headingOf(next.at(-1)))
  }

  /** The pages that are in the document now, in order. */
  #read(root: HTMLElement): Entry[] {
    const next = Array.from(root.children)
      .map(element => this.#entries.get(element))
      .filter(entry => entry !== undefined)
    this.#list = next
    this.pages = next.map(entry => entry.page)
    this.top = next.at(-1)?.element
    return next
  }

  /** A page came on top: it moves in, and takes focus. */
  #push(root: HTMLElement, top: Entry): void {
    // What was pressed, where a press gives no focus to a button (Safari), else what has focus.
    const pressed = provided(root, ShellHost)?.shell?.origin
    const opener = pressed && root.contains(pressed) ? pressed : root.ownerDocument.activeElement
    if (opener instanceof HTMLElement && root.contains(opener)) top.returnTo = opener
    top.element.setAttribute('data-motion', 'push')
    focus(headingOf(top))
  }

  /**
   * The page that went is not in the document: the app removed it. Its element goes back in for
   * the time of its motion, inert and with no name for a harness, and then goes for good.
   *
   * shortcut: a motion with no end in the shell (the shell has none) keeps it for ever, hidden
   * and inert. Give the wait a limit if an app shows that.
   */
  #leave(root: HTMLElement, gone: Entry): void {
    const element = gone.element
    for (const { name } of Array.from(element.attributes)) {
      if (name.startsWith('data-test-jn')) element.removeAttribute(name)
    }
    element.removeAttribute('data-motion')
    element.setAttribute('data-state', 'closed')
    element.setAttribute('aria-hidden', 'true')
    element.inert = true
    root.append(element)
    element.scrollTop = gone.scrollTop
    // It goes when nothing moves: a change of the document is a layout, which must not run in
    // the frames of a motion (the spring of the control that was pressed is longer).
    const shell = root.closest<HTMLElement>('[data-jn-app-shell]') ?? root
    const leave = () => (shellMoves(shell) ? later(POP_WAIT, leave) : element.remove())
    later(POP_TIME, leave)
  }
}

interface ShellStackSignature {
  Element: HTMLElement
  Args: {
    Positional: [state: ShellStackState]
    Named: {
      /** Whether this is the stack that shows: the rail gives it the Back control. */
      active: boolean
      /** Goes to the first page, in place of a `back()` of each page over it. */
      onRoot?: () => void
    }
  }
}

/** The work of a `ShellStack` root: it holds the pages, and tells the shell while it shows. */
export class shellStack extends Modifier<ShellStackSignature> {
  #state: ShellStackState | undefined

  override modify(
    element: HTMLElement,
    [state]: [ShellStackState],
    { active, onRoot }: ShellStackSignature['Args']['Named'],
  ): void {
    const shell = () => provided(element, ShellHost)?.shell
    const leave = () => {
      const host = shell()
      if (host?.stack === state) host.stack = undefined
    }
    if (!this.#state) {
      this.#state = state
      state.attach(element)
      registerDestructor(this, leave)
    }
    state.onRoot = onRoot
    // The shell has read its stack in this render: tell it after.
    afterRender(() => {
      const host = shell()
      if (active && host) host.stack = state
      else if (!active) leave()
    })
  }
}

interface ShellStackPageSignature {
  Element: HTMLElement
  Args: { Positional: [state: ShellStackState | undefined, page: ShellStackPage] }
}

/** Tells a stack of one of its pages: `{{shellStackPage state page}}` on the page. */
export class shellStackPage extends Modifier<ShellStackPageSignature> {
  #added = false

  override modify(
    element: HTMLElement,
    [state, page]: [ShellStackState | undefined, ShellStackPage],
  ): void {
    if (this.#added || !state) return
    this.#added = true
    registerDestructor(this, state.add(element, page))
  }
}
