import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { Search as SearchIcon } from 'lucide'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { controllable } from '@ember-joinery/primitives/controllable-state'
import { t } from '@ember-joinery/primitives/i18n'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import Icon from './icon.gts'
import { messages } from '../messages.ts'

/** `bar` is attached to the edge, full width. `floating` is a capsule inset from the edges. */
export type TabBarVariant = 'bar' | 'floating'

/** The edge the bar sticks to. A `top` bar is always the `floating` capsule, centred. */
export type TabBarPlacement = 'bottom' | 'top'

/** How far the scroll container must move before the bar changes, in CSS pixels. */
const SCROLL_THRESHOLD = 8

/** The `item` modifier: the classes and attributes of an item, for an element of your own. */
const item = part<HTMLElement, { current?: boolean }>(named => ({
  class: 'jn-tab-bar-item',
  attributes: {
    'data-slot': 'tab-bar-item',
    'data-test-jn-part': 'item',
    // Without `current`, the element keeps its own `aria-current`.
    'aria-current': named.current ? 'page' : undefined,
  },
}))

export interface TabBarItemSignature {
  Args: {
    /** Where the link goes. */
    href?: string
    /** Whether it is the section the user is in: it gets `aria-current="page"`. */
    current?: boolean
    /**
     * A count (a number or a string) or, with `true`, a dot. `0` and `''` show nothing. Assistive
     * technology hears `@badgeLabel`.
     */
    badge?: string | number | boolean
    /** What the badge says. Default `3 new` for a count, `New` for a dot. */
    badgeLabel?: string
    /** The tag to render instead of `a`, such as `button`. */
    as?: TagName
  }
  Blocks: {
    /** An icon (an `<svg>`), then the label in a `<span>`. */
    default: []
  }
  Element: HTMLAnchorElement
}

const scrollTopOf = (target: Document | Element): number =>
  'scrollingElement' in target ? (target.scrollingElement?.scrollTop ?? 0) : target.scrollTop

const isDot = (badge: unknown): boolean => badge === true

const Item: TOC<TabBarItemSignature> = <template>
  <As
    @as={{@as}}
    @tag="a"
    href={{@href}}
    aria-current={{if @current "page"}}
    class="jn-tab-bar-item"
    data-slot="tab-bar-item"
    data-test-jn-part="item"
    ...attributes
  >
    {{yield}}
    {{#if @badge}}
      <span
        class="jn-tab-bar-badge"
        data-dot={{if (isDot @badge) ""}}
        aria-hidden="true"
        data-test-jn-part="badge"
      >{{unless (isDot @badge) @badge}}</span>
      <span class="jn-tab-bar-badge-label" data-test-jn-part="badge-label">{{if
          @badgeLabel
          @badgeLabel
          (if
            (isDot @badge) (t messages.tabBarBadgeDot) (t messages.tabBarBadge (hash count=@badge))
          )
        }}</span>
    {{/if}}
  </As>
</template>

export interface TabBarSearchSignature {
  Args: {
    /** Where the link goes. Without it, the search is a `<button type="button">`. */
    href?: string
    /** Its name for assistive technology. Default `Search`. */
    label?: string
    /** Whether the user is in the search section: it gets `aria-current="page"`. */
    current?: boolean
    /** The tag to render instead of `a` or `button`. */
    as?: TagName
    /** Set by the bar: whether the search is a capsule of its own, and so a material. */
    floating: boolean
  }
  Element: HTMLElement
}

const searchTag = (as: TagName | undefined, href: string | undefined): TagName =>
  as ?? (href ? 'a' : 'button')

const buttonType = (tag: TagName): string | undefined => (tag === 'button' ? 'button' : undefined)

const Search: TOC<TabBarSearchSignature> = <template>
  {{#let (searchTag @as @href) as |tag|}}
    <As
      @as={{tag}}
      @tag="a"
      href={{@href}}
      type={{buttonType tag}}
      aria-label={{if @label @label (t messages.tabBarSearch)}}
      aria-current={{if @current "page"}}
      class="jn-tab-bar-search {{if @floating 'jn-material'}}"
      data-material="bar"
      data-slot="tab-bar-search"
      data-test-jn-part="search"
      ...attributes
    ><Icon @icon={{SearchIcon}} /></As>
  {{/let}}
</template>

export interface TabBarAccessorySignature {
  Args: {
    /** The tag to render instead of `div`. */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

const Accessory: TOC<TabBarAccessorySignature> = <template>
  <As
    @as={{@as}}
    class="jn-tab-bar-accessory jn-material"
    data-material="bar"
    data-slot="tab-bar-accessory"
    data-test-jn-part="accessory"
    ...attributes
  >{{yield}}</As>
</template>

/** What a tab bar yields: its parts. */
export interface TabBarParts {
  /** One section of the app: an `<a>` with an icon over a label. */
  Item: typeof Item
  /**
   * Makes your own element an item (`<LinkTo @route="inbox" {{bar.item}}>`). The `active` class
   * or `aria-current="page"` shows it as the current item; `current=true` sets `aria-current`.
   */
  item: PartModifier<HTMLElement, { current?: boolean }>
  /** A round search item at the inline end. In `floating`, a capsule of its own. */
  Search: WithBoundArgs<typeof Search, 'floating'>
  /** A strip above the bar, such as a mini player. */
  Accessory: typeof Accessory
}

export interface TabBarSignature {
  Args: {
    /** The name of the `<nav>` for assistive technology. Default `Tabs`. */
    label?: string
    /** Default `bar`. `floating` is a capsule above the bottom safe area. */
    variant?: TabBarVariant
    /** Default `bottom`. `top` is a centred capsule below the top safe area. */
    placement?: TabBarPlacement
    /**
     * Whether a scroll down minimizes the bar and a scroll up restores it. It listens to the
     * nearest scroll container around the bar, or the window. Default `false`.
     */
    minimizeOnScroll?: boolean
    /** The scroll container to listen to, when the bar is not inside it. */
    scrollElement?: Element | null
    /** Whether the bar is minimized, controlled. */
    minimized?: boolean
    /** Called with each new minimized state. */
    onMinimizedChange?: (minimized: boolean) => void
    /** Its name, for `TabBarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [TabBarParts] }
  Element: HTMLElement
}

/**
 * The tab bar of a phone or tablet app: links to the top-level sections. Joinery's own (shadcn/ui
 * has none). It is navigation, so it is a `<nav>` of links, not a `tablist`: the current item has
 * `aria-current="page"`.
 *
 *   <TabBar as |bar|>
 *     <bar.Item @href="/" @current={{true}}><Icon @icon={{House}} /><span>Home</span></bar.Item>
 *     <LinkTo @route="inbox" {{bar.item}}><Icon @icon={{Inbox}} /><span>Inbox</span></LinkTo>
 *     <bar.Search @href="/search" />
 *   </TabBar>
 *
 * The bar sticks to its edge and keeps clear of the safe areas. Its surface is a material. In an
 * app shell's `Footer`, set `--app-shell-footer-height` to `3.0625rem` (`4rem` for `floating`)
 * and give the footer `@material={{false}} @scrollEdge="none"`.
 */
export default class TabBar extends Component<TabBarSignature> {
  minimized = controllable(this, 'minimized', false)

  /** The last scroll position of each scroll container. */
  #last = new WeakMap<object, number>()

  /** One passive listener hears every scroll in the document: a scroll event does not bubble. */
  root = part<HTMLElement>(() => ({
    element: element => {
      const doc = element.ownerDocument
      const scrolled = (event: Event): void => this.#scrolled(element, event)
      doc.addEventListener('scroll', scrolled, { capture: true, passive: true })
      return () => doc.removeEventListener('scroll', scrolled, { capture: true })
    },
  }))

  get placement(): TabBarPlacement {
    return this.args.placement ?? 'bottom'
  }

  get variant(): TabBarVariant {
    return this.placement === 'top' ? 'floating' : (this.args.variant ?? 'bar')
  }

  get floating(): boolean {
    return this.variant === 'floating'
  }

  #scrolled(root: HTMLElement, event: Event): void {
    if (!this.args.minimizeOnScroll) return
    const target = event.target as Document | Element
    const wanted = this.args.scrollElement
    if (wanted ? target !== wanted : !target.contains(root)) return
    const top = scrollTopOf(target)
    const known = this.#last.has(target)
    const last = this.#last.get(target) ?? top
    if (known && Math.abs(top - last) < SCROLL_THRESHOLD) return
    this.#last.set(target, top)
    if (top !== last) this.minimized.set(top > last && top > 0)
  }

  <template>
    <nav
      aria-label={{if @label @label (t messages.tabBarLabel)}}
      class="jn-tab-bar"
      data-slot="tab-bar"
      data-variant={{this.variant}}
      data-placement={{this.placement}}
      data-minimized={{if this.minimized.value ""}}
      data-test-jn="tab-bar"
      data-test-jn-name={{@name}}
      ...attributes
      {{this.root}}
    >
      <div
        class="jn-tab-bar-surface jn-material"
        data-material="bar"
        data-scroll-edge={{unless this.floating "soft"}}
        data-scroll-edge-side="top"
        data-slot="tab-bar-surface"
        data-test-jn-part="surface"
      >{{yield
          (hash
            Item=Item item=item Search=(component Search floating=this.floating) Accessory=Accessory
          )
        }}</div>
    </nav>
  </template>
}
