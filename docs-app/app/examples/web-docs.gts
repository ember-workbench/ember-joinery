import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { BookOpen, Menu, Search } from 'lucide'
import { AppShell, Button, Icon, Select, Sheet } from '@ember-joinery/ember'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import Article from './web-docs/article.gts'
import DocsSearch from './web-docs/docs-search.gts'
import DocsTree from './web-docs/docs-tree.gts'
import TableOfContents from './web-docs/table-of-contents.gts'
import { PAGES, VERSIONS } from './web-docs/data.ts'

/** A heading is current when its top is this near the shell's header, in pixels. */
const CURRENT_LINE = 32

export default class WebDocs extends Component {
  /** The id of the page that shows. In an app, the router holds this. */
  @tracked current = PAGES[0]!.id
  @tracked version = VERSIONS[0]!
  @tracked searchOpen = false
  @tracked drawerOpen = false

  /** The id of the heading that the reader is at. Without one, it is the first heading. */
  @tracked heading: string | undefined

  /** The edge that the phone's sheet comes from: the start of the line. */
  @tracked side: 'left' | 'right' = 'left'

  get index(): number {
    return PAGES.findIndex(page => page.id === this.current)
  }

  get page() {
    return PAGES[this.index]!
  }

  get previous() {
    return PAGES[this.index - 1]
  }

  get next() {
    return PAGES[this.index + 1]
  }

  get currentHeading(): string {
    return this.heading ?? this.page.sections[0]!.id
  }

  /** A link of the table of contents set the heading. It stays until the reader scrolls. */
  #held = false

  /**
   * Marks the heading that the reader is at while the page scrolls: the last heading that is
   * at the line below the shell's header. It listens in the window that the article renders in.
   */
  spy: PartModifier = part(() => ({
    element: article => {
      const doc = article.ownerDocument
      const header = article.closest('[data-jn-app-shell]')?.querySelector('header')
      const measure = () => {
        if (this.isDestroying) return
        const direction = doc.defaultView?.getComputedStyle(article).direction
        const side = direction === 'rtl' ? 'right' : 'left'
        if (side !== this.side) this.side = side
        if (this.#held) return
        const line = (header?.getBoundingClientRect().bottom ?? 0) + CURRENT_LINE
        const above = [...article.querySelectorAll('h2[id]')].filter(
          heading => heading.getBoundingClientRect().top <= line,
        )
        const id = above.at(-1)?.id
        if (id !== this.heading) this.heading = id
      }
      const release = () => {
        this.#held = false
      }
      // Not in this render, which read the values already.
      queueMicrotask(measure)
      // A scroll event does not bubble, so this listens in the capture phase.
      doc.addEventListener('scroll', measure, true)
      // The reader starts to scroll with one of these. A scroll that a link makes has none.
      const starts = ['wheel', 'touchmove', 'keydown', 'pointerdown'] as const
      for (const type of starts) doc.addEventListener(type, release, true)
      return () => {
        doc.removeEventListener('scroll', measure, true)
        for (const type of starts) doc.removeEventListener(type, release, true)
      }
    },
  }))

  setVersion = (version: string): void => {
    this.version = version
  }

  setSearch = (open: boolean): void => {
    this.searchOpen = open
  }

  setDrawer = (open: boolean): void => {
    this.drawerOpen = open
  }

  /** Shows a page from the start, and closes the search and the sheet. */
  open = (id: string): void => {
    this.current = id
    this.heading = undefined
    this.#held = false
    this.searchOpen = false
    this.drawerOpen = false
  }

  pick = (id: string, event: Event): void => {
    event.preventDefault()
    this.open(id)
    ;(event.currentTarget as HTMLElement).ownerDocument.defaultView?.scrollTo(0, 0)
  }

  /** A link of the table of contents: scrolls to its heading and marks it. */
  pickHeading = (id: string, event: Event): void => {
    event.preventDefault()
    this.heading = id
    this.#held = true
    ;(event.currentTarget as HTMLElement).ownerDocument.getElementById(id)?.scrollIntoView()
  }

  <template>
    <AppShell as |shell|>
      <shell.Header class="gap-2 px-3 md:px-4">
        <Sheet @open={{this.drawerOpen}} @onOpenChange={{this.setDrawer}} as |sheet|>
          {{! With a rail, the menu button is in it. }}
          <shell.Toolbar>
            <Button
              @variant="ghost"
              @size="icon"
              class="lg:hidden"
              aria-label="Open the navigation"
              {{sheet.trigger}}
            >
              <Icon @icon={{Menu}} />
            </Button>
          </shell.Toolbar>
          {{#unless shell.hasToolbar}}
            <Button
              @variant="ghost"
              @size="icon"
              class="size-11 lg:hidden"
              aria-label="Open the navigation"
              {{sheet.trigger}}
            >
              <Icon @icon={{Menu}} />
            </Button>
          {{/unless}}
          <sheet.Content @side={{this.side}} class="w-72">
            <sheet.Header>
              <sheet.Title>Fernbank Docs</sheet.Title>
              <sheet.Description>The sections of the documentation.</sheet.Description>
            </sheet.Header>
            <nav aria-label="Documentation" class="overflow-y-auto px-2 pb-4">
              <DocsTree @current={{this.current}} @onPick={{this.pick}} />
            </nav>
          </sheet.Content>
        </Sheet>
        <span class="flex items-center gap-2 text-sm font-semibold">
          <Icon @icon={{BookOpen}} class="size-4" />
          Fernbank Docs
        </span>
        <span class="flex-1"></span>
        <Button
          @name="search"
          @variant="outline"
          class="max-md:size-11 md:w-56 md:justify-start"
          aria-label="Search the documentation"
          {{on "click" (fn this.setSearch true)}}
        >
          <Icon @icon={{Search}} />
          <span class="max-md:hidden">Search...</span>
        </Button>
        <DocsSearch
          @open={{this.searchOpen}}
          @onOpenChange={{this.setSearch}}
          @onOpen={{this.open}}
        />
        <Select @value={{this.version}} @onValueChange={{this.setVersion}} as |s|>
          <s.Trigger aria-label="Version" class="max-md:h-11"><s.Value /></s.Trigger>
          <s.Content>
            {{#each VERSIONS as |version|}}
              <s.Item @value={{version}}>{{version}}</s.Item>
            {{/each}}
          </s.Content>
        </Select>
      </shell.Header>

      <shell.Sidebar
        @label="Documentation"
        @material={{true}}
        class="hidden h-full w-64 border-e border-border p-3 lg:block"
      >
        <DocsTree @current={{this.current}} @onPick={{this.pick}} />
      </shell.Sidebar>

      <shell.Main>
        <Article
          @page={{this.page}}
          @version={{this.version}}
          @previous={{this.previous}}
          @next={{this.next}}
          @onPick={{this.pick}}
          {{this.spy}}
        />
      </shell.Main>

      <shell.Aside @as="nav" @label="On this page" class="hidden w-56 px-4 py-8 xl:block">
        <TableOfContents
          @sections={{this.page.sections}}
          @current={{this.currentHeading}}
          @onPick={{this.pickHeading}}
        />
      </shell.Aside>
    </AppShell>
  </template>
}
