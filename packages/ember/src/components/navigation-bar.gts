import type { TOC } from '@ember/component/template-only'
import type { ComponentLike } from '@glint/template'
import { staticPart, type StaticPartSignature } from '../-private/static-part.gts'
import { taggedPart, type TaggedPartSignature } from '../-private/tagged-part.gts'

/** What the bar draws where content scrolls under it: a fade, a line, or nothing. */
export type NavigationBarScrollEdge = 'soft' | 'hard' | 'none'

const Leading = staticPart({
  class: 'jn-navigation-bar-leading',
  slot: 'navigation-bar-leading',
  part: 'leading',
})
const Trailing = staticPart({
  class: 'jn-navigation-bar-trailing',
  slot: 'navigation-bar-trailing',
  part: 'trailing',
})
const Title = taggedPart<HTMLHeadingElement>({
  tag: 'h1',
  class: 'jn-navigation-bar-title',
  slot: 'navigation-bar-title',
  part: 'title',
})

/**
 * The large title of a `<NavigationBar @largeTitle={{true}}>`. Render it as the first thing in
 * the content that scrolls, after the bar, with the same text as the bar's `Title`:
 *
 *   <NavigationBar @largeTitle={{true}} as |bar|>
 *     <bar.Title>Contacts</bar.Title>
 *   </NavigationBar>
 *   <NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
 *
 * It is a copy for the eye (`aria-hidden="true"`): the bar's `Title` is the heading.
 */
export const NavigationBarLargeTitle = taggedPart({
  tag: 'div',
  class: 'jn-navigation-bar-large-title',
  slot: 'navigation-bar-large-title',
  part: 'large-title',
  attributes: { 'aria-hidden': 'true' },
})

/** What a navigation bar yields: its parts. */
export interface NavigationBarParts {
  /** The start of the bar: the back button goes here. */
  Leading: ComponentLike<StaticPartSignature>
  /** The title, in the centre: an `<h1>` (or `@as`) that truncates. */
  Title: ComponentLike<TaggedPartSignature<HTMLHeadingElement>>
  /** The end of the bar: the screen's actions. */
  Trailing: ComponentLike<StaticPartSignature>
}

const PARTS: NavigationBarParts = { Leading, Title, Trailing }

const edge = (value: NavigationBarScrollEdge | undefined): string | undefined =>
  value === 'none' ? undefined : (value ?? 'soft')

export interface NavigationBarSignature {
  Args: {
    /**
     * Whether the screen has a `NavigationBarLargeTitle` at the top of its content. The bar
     * then shows its `Title`, its material and its edge only when the content scrolls under it
     * (where the browser has scroll-driven animations). Default `false`.
     */
    largeTitle?: boolean
    /** What it draws where content scrolls under it. Default `soft`, a fade. */
    scrollEdge?: NavigationBarScrollEdge
    /** Its name, for `NavigationBarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [NavigationBarParts] }
  Element: HTMLElement
}

/**
 * The bar at the top of a screen on a phone, as the iOS navigation bar: a back button, a title
 * in the centre, and actions. Joinery's own (shadcn/ui has none). It is a `<header>`, 2.75rem
 * tall, sticky at the top of what scrolls, and a material that keeps clear of the safe areas.
 *
 *   <NavigationBar as |bar|>
 *     <bar.Leading><stack.BackButton /></bar.Leading>
 *     <bar.Title>Ada Lovelace</bar.Title>
 *     <bar.Trailing><Button @variant="ghost" @size="sm">Edit</Button></bar.Trailing>
 *   </NavigationBar>
 */
const NavigationBar: TOC<NavigationBarSignature> = <template>
  <header
    class="jn-navigation-bar jn-material"
    data-material="bar"
    data-scroll-edge={{edge @scrollEdge}}
    data-large-title={{if @largeTitle ""}}
    data-slot="navigation-bar"
    data-test-jn="navigation-bar"
    data-test-jn-name={{@name}}
    ...attributes
  >{{yield PARTS}}</header>
</template>

export default NavigationBar
