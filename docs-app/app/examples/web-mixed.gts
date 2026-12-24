import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { AppShell, Icon, NavigationBar, NavigationStack, TabBar } from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import SectionNav from './web-mixed/section-nav.gts'
import SectionPage from './web-mixed/section-page.gts'
import SiteHeader from './web-mixed/site-header.gts'
import UserMenu from './web-mixed/user-menu.gts'
import { SECTIONS, type Section, type SubPage } from './web-mixed/data.ts'

const is = (a: string, b: string) => a === b

/**
 * Top navigation for level 1 and side navigation for level 2. The header holds the sections, and
 * the sidebar holds the pages of the current section. On a phone the sections are a tab bar, and
 * each tab is a stack: the list of its pages, then one page.
 */
export default class WebMixed extends Component {
  /** The level-1 section that shows. An app with a router has routes instead. */
  @tracked section = 'projects'

  /** The level-2 page that shows. */
  @tracked page = 'all-projects'

  /** Whether the window is as narrow as a phone. */
  @tracked phone = false

  /** The depth of the phone's stack: 0 is the list of pages, 1 is a page. */
  @tracked depth = 0

  get currentSection(): Section {
    return SECTIONS.find(section => section.id === this.section)!
  }

  get currentPage(): SubPage {
    const pages = this.currentSection.pages
    return pages.find(page => page.id === this.page) ?? pages[0]!
  }

  /** Shows a section, at its first page. A link gives its click, and the link then goes nowhere. */
  showSection = (id: string, event?: Event) => {
    event?.preventDefault()
    this.section = id
    this.page = this.currentSection.pages[0]!.id
    this.depth = 0
  }

  /** Shows a page. On a phone this pushes the page on the stack. */
  showPage = (id: string, event?: Event) => {
    event?.preventDefault()
    this.page = id
    this.depth = 1
  }

  back = () => (this.depth = 0)

  /** Reads the width of the window the shell is in, and again each time it crosses 768px. */
  watchWidth = part(() => ({
    element: element => {
      const query = element.ownerDocument.defaultView?.matchMedia('(max-width: 767px)')
      if (!query) return
      const read = () => {
        if (!this.isDestroying && query.matches !== this.phone) this.phone = query.matches
      }
      // Not during this render, which has read `phone` already.
      queueMicrotask(read)
      query.addEventListener('change', read)
      return () => query.removeEventListener('change', read)
    },
  }))

  <template>
    <AppShell
      @fullscreen={{true}}
      style="--app-shell-footer-height: 3.0625rem"
      {{this.watchWidth}}
      as |shell|
    >
      {{#unless this.phone}}
        <shell.Header class="gap-2 px-4">
          <SiteHeader @section={{this.section}} @onSection={{this.showSection}} />
        </shell.Header>
        <shell.Sidebar
          @label={{this.currentSection.title}}
          @material={{true}}
          class="w-56 border-e border-border"
        >
          <SectionNav
            @pages={{this.currentSection.pages}}
            @current={{this.page}}
            @onPage={{this.showPage}}
          />
        </shell.Sidebar>
      {{/unless}}
      <shell.Main>
        {{#if this.phone}}
          <NavigationStack
            @depth={{this.depth}}
            @onBack={{this.back}}
            @edgeSwipe={{false}}
            as |stack|
          >
            <NavigationBar as |bar|>
              <bar.Leading>
                <stack.BackButton @label={{this.currentSection.title}} class="min-h-11" />
              </bar.Leading>
              <bar.Title>
                {{if this.depth this.currentPage.title this.currentSection.title}}
              </bar.Title>
              <bar.Trailing><UserMenu /></bar.Trailing>
            </NavigationBar>
            {{#if this.depth}}
              <SectionPage @page={{this.currentPage}} @titled={{false}} />
            {{else}}
              <nav aria-label={{this.currentSection.title}}>
                <SectionNav
                  @pages={{this.currentSection.pages}}
                  @chevron={{true}}
                  @onPage={{this.showPage}}
                />
              </nav>
            {{/if}}
          </NavigationStack>
        {{else}}
          <SectionPage @page={{this.currentPage}} @titled={{true}} />
        {{/if}}
      </shell.Main>
      {{#if this.phone}}
        <shell.Footer @material={{false}} @scrollEdge="none">
          <TabBar @label="Sections" as |bar|>
            {{#each SECTIONS as |section|}}
              <bar.Item
                @href="#"
                @current={{is section.id this.section}}
                {{on "click" (fn this.showSection section.id)}}
              >
                <Icon @icon={{section.icon}} /><span>{{section.title}}</span>
              </bar.Item>
            {{/each}}
          </TabBar>
        </shell.Footer>
      {{/if}}
    </AppShell>
  </template>
}
