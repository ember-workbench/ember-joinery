import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Plus } from 'lucide'
import {
  AppShell,
  Button,
  Icon,
  NavigationBar,
  NavigationStack,
  ShellToolbarItems,
  TabBar,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import AppRail from './web-rail/app-rail.gts'
import ViewNav from './web-rail/view-nav.gts'
import ViewPage from './web-rail/view-page.gts'
import { APPS, PRODUCT, type RailApp, type View } from './web-rail/data.ts'

const is = (a: string, b: string) => a === b

/**
 * An icon rail with a second-tier sidebar. The rail holds the apps, and the sidebar beside it
 * holds the views of the current app. On a phone the rail is a tab bar, and each tab is a stack:
 * the list of its views, then one view.
 */
export default class WebRail extends Component {
  /** The app that shows. An app with a router has routes instead. */
  @tracked app = 'mail'

  /** The view of the app that shows. */
  @tracked view = 'inbox'

  /** Whether the window is as narrow as a phone. */
  @tracked phone = false

  /** The depth of the phone's stack: 0 is the list of views, 1 is a view. */
  @tracked depth = 0

  get currentApp(): RailApp {
    return APPS.find(app => app.id === this.app)!
  }

  get currentView(): View {
    const views = this.currentApp.views
    return views.find(view => view.id === this.view) ?? views[0]!
  }

  /** Shows an app, at its first view. A link gives its click, and the link then goes nowhere. */
  showApp = (id: string, event?: Event) => {
    event?.preventDefault()
    this.app = id
    this.view = this.currentApp.views[0]!.id
    this.depth = 0
  }

  /** Shows a view. On a phone this pushes the view on the stack. */
  showView = (id: string, event?: Event) => {
    event?.preventDefault()
    this.view = id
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
      @layout="alt"
      @fullscreen={{true}}
      style="--app-shell-footer-height: 3.0625rem"
      {{this.watchWidth}}
      as |shell|
    >
      {{#unless this.phone}}
        {{! One navigation landmark holds the two tiers. The region is the material. }}
        <shell.Sidebar @material={{true}} class="flex border-e border-border">
          <AppRail @app={{this.app}} @onApp={{this.showApp}} />
          <ViewNav
            @app={{this.currentApp}}
            @current={{this.view}}
            @onView={{this.showView}}
            class="w-52"
          />
        </shell.Sidebar>
        <shell.Header class="gap-2 px-4">
          <span class="flex-1 truncate text-sm font-semibold">
            {{PRODUCT}}
            <span class="font-normal text-muted-foreground">/ {{this.currentApp.title}}</span>
          </span>
          {{! On a screen with a system rail, the app's action goes to the rail. }}
          <ShellToolbarItems>
            <Button @size="sm">
              <Icon @icon={{Plus}} />
              {{this.currentApp.action}}
            </Button>
          </ShellToolbarItems>
        </shell.Header>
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
                <stack.BackButton @label={{this.currentApp.title}} class="min-h-11" />
              </bar.Leading>
              <bar.Title>
                {{if this.depth this.currentView.title this.currentApp.title}}
              </bar.Title>
              <bar.Trailing>
                <ShellToolbarItems>
                  <Button
                    @variant="ghost"
                    @size="icon"
                    class="size-11"
                    aria-label={{this.currentApp.action}}
                  >
                    <Icon @icon={{Plus}} />
                  </Button>
                </ShellToolbarItems>
              </bar.Trailing>
            </NavigationBar>
            {{#if this.depth}}
              <ViewPage @view={{this.currentView}} @titled={{false}} />
            {{else}}
              <nav aria-label={{this.currentApp.title}}>
                <ViewNav @app={{this.currentApp}} @chevron={{true}} @onView={{this.showView}} />
              </nav>
            {{/if}}
          </NavigationStack>
        {{else}}
          <ViewPage @view={{this.currentView}} @titled={{true}} />
        {{/if}}
      </shell.Main>
      {{#if this.phone}}
        <shell.Footer @material={{false}} @scrollEdge="none">
          <TabBar @label="Apps" as |bar|>
            {{#each APPS as |app|}}
              <bar.Item
                @href="#"
                @current={{is app.id this.app}}
                {{on "click" (fn this.showApp app.id)}}
              >
                <Icon @icon={{app.icon}} /><span>{{app.title}}</span>
              </bar.Item>
            {{/each}}
          </TabBar>
        </shell.Footer>
      {{/if}}
    </AppShell>
  </template>
}
