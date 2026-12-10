import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronLeft } from 'lucide'
import { isUndefined } from '@sindresorhus/is'
import { Provide, provided } from '@ember-joinery/primitives/dom-context'
import { idFor } from '@ember-joinery/primitives/id'
import { t } from '@ember-joinery/primitives/i18n'
import {
  ShellStackState,
  shellStack,
  shellStackPage,
  type ShellStackPage as StackPage,
} from '@ember-joinery/primitives/shell'
import Icon from './icon.gts'
import { messages } from '../messages.ts'

/** What a shell stack yields. */
export interface ShellStackParts {
  /** How many pages are over the first one: 0 at the root. */
  depth: number
  /** Goes back one page: the `@onBack` of the page on top. */
  back: () => void
  /** Goes back to the first page: `@onRoot`, else the `@onBack` of each page over it. */
  toRoot: () => void
}

export interface ShellStackSignature {
  Args: {
    /**
     * Whether this is the stack that shows. Default `true`. An app with sections gives `false`
     * to the stack of each section that does not show: it stays rendered, hidden and inert, so
     * each of its pages keeps its scroll position. The rail gives the Back control to the stack
     * that shows.
     */
    active?: boolean
    /**
     * Called to go to the first page, when the user presses the tab that is already chosen. An
     * app with routes makes the transition to the root route here. Default: the `@onBack` of
     * each page over the first, from the top.
     */
    onRoot?: () => void
    /** Its name, for `ShellStackHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /** The pages: each a `<ShellPage>`, the root first. An app with routes puts `{{outlet}}` here. */
    default: [ShellStackParts]
  }
  Element: HTMLDivElement
}

/**
 * The drill-down stack of one section of the app shell: a root page, and the pages that a row
 * pushes over it. Joinery's own. Put it in `shell.Main`, and render one `<ShellPage>` for each
 * page that is open, the root first:
 *
 *   <shell.Main>
 *     <ShellStack>
 *       <ShellPage @title="Posts">…a row for each post…</ShellPage>
 *       {{#if this.post}}
 *         <ShellPage @title={{this.post.title}} @onBack={{this.closePost}}>…</ShellPage>
 *       {{/if}}
 *     </ShellStack>
 *   </shell.Main>
 *
 * The app owns which pages are open: its state, or its router (nested routes, each with a
 * `<ShellPage>` and an `{{outlet}}` after it). The stack reads the pages from the document. A
 * page that comes over the others moves in from the right on the spring with no bounce, and
 * focus goes to its heading. A page that goes moves out to the right on the calm curve, and
 * focus goes back to the row that opened it. The page under the top one keeps its scroll
 * position, and is hidden and inert while it is covered. A page that takes the place of another
 * (a placeholder, then the page with its data) does not move. Escape does not go back.
 *
 * The shell gives the Back control: while the stack that shows has depth, the rail (and the
 * floating controls) start with a button named `Back to` and the title of the page before, in
 * the place of the menu button. Each page over the root shows the title of the page before
 * over its own title, which is a Back control too, and the only one on a desktop.
 *
 * It is not `NavigationStack`: that one shows one screen at a time and moves it in a view
 * transition of the router. This one keeps each page rendered, so a covered page keeps its
 * scroll position, and each section keeps its own stack.
 *
 * Each page scrolls in its own box, so use it in a shell whose content does not scroll with
 * the document (`@fullscreen`, or the rail in the strip).
 */
export class ShellStack extends Component<ShellStackSignature> {
  readonly state = new ShellStackState()

  get isActive(): boolean {
    return this.args.active !== false
  }

  <template>
    <div
      data-jn-shell-stack
      data-active={{if this.isActive ""}}
      data-depth={{this.state.depth}}
      inert={{not this.isActive}}
      data-test-jn="shell-stack"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{shellStack this.state active=this.isActive onRoot=@onRoot}}
    >
      <Provide @data={{this.state}} @key={{ShellStackState}} @element={{false}}>
        {{yield (hash depth=this.state.depth back=this.state.back toRoot=this.state.toRoot)}}
      </Provide>
    </div>
  </template>
}

function not(value: boolean): boolean {
  return !value
}

export interface ShellPageSignature {
  Args: {
    /** Its title: its heading, and the name of the Back control of the page over it. */
    title: string
    /**
     * Called to go back from this page: remove it from the pages that the app renders (a
     * transition to the route before). The root page needs none.
     */
    onBack?: () => void
    /** Its name, for `ShellPageHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /** Its content, under its heading. It can be a placeholder first, and the content later. */
    default: []
  }
  Element: HTMLElement
}

/**
 * A page of a `ShellStack`: a `<section>` that scrolls in its own box, with its title as its
 * heading. Over the heading, a page that is not the root shows the title of the page before: a
 * Back control named `Back to` and that title.
 *
 * It renders at once. Do not wait for its data before you render it: show a placeholder in its
 * block, and then the content. The page does not move again when the content comes.
 */
export class ShellPage extends Component<ShellPageSignature> implements StackPage {
  readonly marker = isUndefined(globalThis.document) ? undefined : document.createTextNode('')

  /** The stack around it, or `undefined` with none (or no DOM). */
  get stack(): ShellStackState | undefined {
    return this.marker && provided(this.marker, ShellStackState)
  }

  get title(): string {
    return this.args.title
  }

  /** The title of the page under it, or `undefined` for the root. */
  get previous(): string | undefined {
    return this.stack?.titleBefore(this)
  }

  get isCovered(): boolean {
    return this.stack?.covers(this) ?? false
  }

  get titleId(): string {
    return idFor(this, 'title')
  }

  back = (): void => {
    this.args.onBack?.()
  }

  <template>
    {{this.marker}}
    <section
      aria-labelledby={{this.titleId}}
      tabindex="0"
      inert={{this.isCovered}}
      data-jn-shell-page
      data-test-jn="shell-page"
      data-test-jn-name={{@name}}
      ...attributes
      {{shellStackPage this.stack this}}
    >
      <header data-jn-shell-page-header>
        {{#if this.previous}}
          <button
            type="button"
            aria-label={{t messages.shellBackTo (hash title=this.previous)}}
            data-jn-shell-page-back
            {{on "click" this.back}}
          >
            <Icon @icon={{ChevronLeft}} class="jn-rtl-flip" />{{this.previous}}
          </button>
        {{/if}}
        <h1 id={{this.titleId}} tabindex="-1" data-jn-shell-page-title>{{@title}}</h1>
      </header>
      {{yield}}
    </section>
  </template>
}
