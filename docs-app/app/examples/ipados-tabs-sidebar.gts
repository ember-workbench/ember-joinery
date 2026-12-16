import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { PanelLeft } from 'lucide'
import { AppShell, Button, Icon, NavigationStack, Page } from '@ember-joinery/ember'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import RecipeDetail from './ipados-tabs-sidebar/recipe-detail.gts'
import RecipeList from './ipados-tabs-sidebar/recipe-list.gts'
import SectionSidebar from './ipados-tabs-sidebar/section-sidebar.gts'
import SectionTabs from './ipados-tabs-sidebar/section-tabs.gts'
import { SECTIONS, recipesIn, type Recipe, type Screen } from './ipados-tabs-sidebar/data.ts'

/** Tailwind's `md` breakpoint: below it, the layout is the phone's. */
const PHONE = '(max-width: 47.99rem)'

const is = (a: string, b: string) => a === b

/**
 * The tab bar that becomes a sidebar. A tablet has a capsule of tabs at the top, with a button
 * that replaces it with a sidebar. A phone has the tab bar at the bottom. Each section is a
 * stack of two screens: a list, then a recipe.
 */
export default class IpadosTabsSidebar extends Component {
  /** The screen that shows. An app with a router has a route for each. */
  @tracked screen: Screen = SECTIONS[0]!

  /** The recipe that is open: the second screen of the stack. */
  @tracked recipe: Recipe | undefined

  /** The user's choice on a tablet: the sidebar, or the tab bar. An app can keep it in storage. */
  @tracked sidebar = false

  /** Whether the window is a phone's. A phone always has the tab bar, at the bottom. */
  @tracked isPhone = false

  /** The navigation that shows: `tabs` (a tablet's capsule), `sidebar` or `phone`. */
  get navigation(): 'tabs' | 'sidebar' | 'phone' {
    if (this.isPhone) return 'phone'
    return this.sidebar ? 'sidebar' : 'tabs'
  }

  get depth(): number {
    return this.recipe ? 1 : 0
  }

  get recipes(): Recipe[] {
    return recipesIn(this.screen)
  }

  /** Watches the window that the shell renders in, which in the guide is the preview's frame. */
  watchWidth: PartModifier = part(() => ({
    element: element => {
      const query = element.ownerDocument.defaultView?.matchMedia(PHONE)
      if (!query) return
      const measure = () => {
        if (!this.isDestroying) this.isPhone = query.matches
      }
      // Not in this render, which read the value already.
      queueMicrotask(measure)
      query.addEventListener('change', measure)
      return () => query.removeEventListener('change', measure)
    },
  }))

  /** Shows the first screen of a section or a collection. */
  navigate = (screen: Screen, event: Event) => {
    event.preventDefault()
    this.screen = screen
    this.recipe = undefined
  }

  open = (recipe: Recipe, event: Event) => {
    event.preventDefault()
    this.recipe = recipe
  }

  back = () => {
    this.recipe = undefined
  }

  showSidebar = () => {
    this.sidebar = true
  }

  showTabBar = () => {
    this.sidebar = false
  }

  <template>
    {{! The stack has no router here, so it gets its depth. The whole shell is in it. }}
    <NavigationStack @depth={{this.depth}} @onBack={{this.back}} @edgeSwipe={{false}} as |stack|>
      <AppShell
        @layout="alt"
        @fullscreen={{true}}
        class="[--app-shell-footer-height:3.0625rem] [--app-shell-header-height:4rem]"
        {{this.watchWidth}}
        as |shell|
      >
        {{! On a screen with a rail, the sidebar button goes to the rail. The header then has none. }}
        <shell.Toolbar>
          {{#if (is this.navigation "tabs")}}
            <Button
              @name="show-sidebar"
              @variant="ghost"
              @size="icon"
              class="size-11"
              aria-label="Show sidebar"
              {{on "click" this.showSidebar}}
            >
              <Icon @icon={{PanelLeft}} class="jn-rtl-flip" />
            </Button>
          {{/if}}
        </shell.Toolbar>
        {{#if (is this.navigation "sidebar")}}
          <shell.Sidebar @material={{true}}>
            <SectionSidebar
              @current={{this.screen}}
              @onNavigate={{this.navigate}}
              @onTabBar={{this.showTabBar}}
            />
          </shell.Sidebar>
        {{else if (is this.navigation "tabs")}}
          {{!
            The header is clear: the capsules in it are the materials, and the content scrolls
            below them. A press beside a capsule goes to the content.
          }}
          <shell.Header @material={{false}} @scrollEdge="none" class="pointer-events-none">
            {{#unless shell.hasToolbar}}
              <div
                class="jn-material pointer-events-auto absolute start-[calc(var(--jn-safe-left)+1rem)] top-[calc(var(--jn-safe-top)+0.5rem)] rounded-full shadow-md ring-1 ring-border"
                data-material="bar"
              >
                <Button
                  @name="show-sidebar"
                  @variant="ghost"
                  @size="icon"
                  class="size-14 rounded-full"
                  aria-label="Show sidebar"
                  {{on "click" this.showSidebar}}
                >
                  <Icon @icon={{PanelLeft}} class="jn-rtl-flip" />
                </Button>
              </div>
            {{/unless}}
            {{! The header keeps clear of the top safe area, and the bar does too: one is enough. }}
            <SectionTabs
              @placement="top"
              @current={{this.screen}}
              @onNavigate={{this.navigate}}
              class="w-full self-start"
            />
          </shell.Header>
        {{/if}}

        <shell.Main>
          <Page as |page|>
            {{! Without the clear header, the title is a bar that stays below the status bar. }}
            <page.Header
              @sticky={{if (is this.navigation "tabs") false true}}
              data-scroll-edge="soft"
              class={{if (is this.navigation "tabs") "" "pt-[calc(var(--jn-safe-top)+1rem)]"}}
            >
              {{#if stack.canGoBack}}
                <page.Nav>
                  <stack.BackButton @label={{this.screen.title}} class="h-11" />
                </page.Nav>
              {{/if}}
              <page.Title>{{if this.recipe this.recipe.name this.screen.title}}</page.Title>
              <page.Description>
                {{#if this.recipe}}
                  {{this.recipe.minutes}}
                  min · serves
                  {{this.recipe.serves}}
                {{else}}
                  {{this.screen.description}}
                {{/if}}
              </page.Description>
            </page.Header>
            <page.Body class="pb-[calc(var(--jn-safe-bottom)+1.5rem)]">
              {{#if this.recipe}}
                <RecipeDetail @recipe={{this.recipe}} />
              {{else}}
                <RecipeList
                  @recipes={{this.recipes}}
                  @empty={{this.screen.empty}}
                  @onOpen={{this.open}}
                />
              {{/if}}
            </page.Body>
          </Page>
        </shell.Main>

        {{#if (is this.navigation "phone")}}
          <shell.Footer @material={{false}} @scrollEdge="none">
            <SectionTabs
              @placement="bottom"
              @current={{this.screen}}
              @onNavigate={{this.navigate}}
              class="w-full"
            />
          </shell.Footer>
        {{/if}}
      </AppShell>
    </NavigationStack>
  </template>
}
