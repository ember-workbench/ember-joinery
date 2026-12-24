import type { TOC } from '@ember/component/template-only'
import { As, type TagName } from '@ember-joinery/primitives/as'

/**
 * What a page is for: `panel` (the default) gives its body the full width; `settings` keeps the
 * header's text and the body in a readable column, centred.
 */
export type PageVariant = 'panel' | 'settings'

export interface PagePartSignature {
  Args: {
    /** The tag to render instead of the part's own. */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

export interface PageHeaderSignature {
  Args: {
    /**
     * Whether it stays at the top while the body scrolls under it, as a material
     * (`jn-material`), below an app shell's header. Default `false`.
     */
    sticky?: boolean
    /** The tag to render instead of `header`. */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

const Header: TOC<PageHeaderSignature> = <template>
  <As
    @as={{if @as @as "header"}}
    class={{if @sticky "jn-material"}}
    data-material="bar"
    data-scroll-edge="hard"
    data-sticky={{if @sticky ""}}
    data-jn-page-header
    ...attributes
  >{{yield}}</As>
</template>

const Nav: TOC<PagePartSignature> = <template>
  <As @as={{if @as @as "div"}} data-jn-page-nav ...attributes>{{yield}}</As>
</template>

const Title: TOC<PagePartSignature> = <template>
  <As @as={{if @as @as "h1"}} data-jn-page-title ...attributes>{{yield}}</As>
</template>

const Description: TOC<PagePartSignature> = <template>
  <As @as={{if @as @as "p"}} data-jn-page-description ...attributes>{{yield}}</As>
</template>

const Actions: TOC<PagePartSignature> = <template>
  <As @as={{if @as @as "div"}} data-jn-page-actions ...attributes>{{yield}}</As>
</template>

const HeaderFooter: TOC<PagePartSignature> = <template>
  <As @as={{if @as @as "div"}} data-jn-page-header-footer ...attributes>{{yield}}</As>
</template>

const Body: TOC<PagePartSignature> = <template>
  <As @as={{if @as @as "div"}} data-jn-page-body ...attributes>{{yield}}</As>
</template>

/** What a page yields: its parts. */
export interface PageParts {
  /** The page's header: its nav, title, description, actions and footer. A `<header>`. */
  Header: typeof Header
  /** Before the title: a back button, or a sidebar's trigger. */
  Nav: typeof Nav
  /** The page's title: an `<h1>`. */
  Title: typeof Title
  /** A line under the title, muted. */
  Description: typeof Description
  /** The page's buttons, at the end of the header. */
  Actions: typeof Actions
  /** A row under the header's text: tabs, or a filter bar. */
  HeaderFooter: typeof HeaderFooter
  /** The page's content. */
  Body: typeof Body
}

const PARTS: PageParts = { Header, Nav, Title, Description, Actions, HeaderFooter, Body }

export interface PageSignature {
  Args: {
    /** Default `panel`. `settings` keeps the body in a readable column. */
    variant?: PageVariant
    /** The tag to render instead of `div`, such as `section` or `article`. */
    as?: TagName
    /** Its name, for `PageHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [PageParts] }
  Element: HTMLElement
}

/**
 * One screen of an app: a header (a title, what it is, and its actions) over a body. Joinery's
 * own (shadcn/ui has none): Saas UI's `Page`, in Joinery's terms. It goes in an app shell's
 * `Main`.
 *
 *   <Page as |page|>
 *     <page.Header>
 *       <page.Title>Contacts</page.Title>
 *       <page.Description>Everyone you have talked to.</page.Description>
 *       <page.Actions><Button>Add contact</Button></page.Actions>
 *     </page.Header>
 *     <page.Body>…</page.Body>
 *   </Page>
 *
 * Don't name the block's parameter `p`: a binding by that name turns every `<p>` in the
 * template into a call to it.
 *
 * It wraps the screen's content, so it is a wrapper for the harnesses (`data-test-jn-wrapper`),
 * and its elements are styled by `data-jn-page-*` attributes.
 */
const Page: TOC<PageSignature> = <template>
  <As
    @as={{@as}}
    data-jn-page
    data-variant={{if @variant @variant "panel"}}
    data-test-jn="page"
    data-test-jn-wrapper
    data-test-jn-name={{@name}}
    ...attributes
  >{{yield PARTS}}</As>
</template>

export default Page
