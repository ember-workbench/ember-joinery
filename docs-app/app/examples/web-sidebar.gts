import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Plus } from 'lucide'
import {
  AppShell,
  Button,
  Icon,
  Page,
  ShellToolbarItems,
  SidebarProvider,
} from '@ember-joinery/ember'
import { isRTL } from '@ember-joinery/primitives/direction'
import { part } from '@ember-joinery/primitives/part'
import AppSidebar from './web-sidebar/app-sidebar.gts'
import EmptyScreen from './web-sidebar/empty-screen.gts'
import OverviewScreen from './web-sidebar/overview-screen.gts'
import ShipmentsScreen from './web-sidebar/shipments-screen.gts'
import SiteHeader from './web-sidebar/site-header.gts'
import { SCREENS, type Screen } from './web-sidebar/data.ts'

const is = (a: string, b: string) => a === b

/**
 * The full-height sidebar frame. The `SidebarProvider` goes round the `AppShell`, so the header
 * can hold the trigger. The shell is fullscreen: only the content scrolls, below the header.
 */
export default class WebSidebar extends Component {
  /** The screen that shows: a key of `SCREENS`. An app with a router has routes instead. */
  @tracked screen = 'overview'

  /** Whether the text runs right to left. The Sidebar's `@side` is physical, so it needs this. */
  @tracked rtl = false

  get current(): Screen {
    return SCREENS[this.screen]!
  }

  /** Shows a screen. A link gives its click, and the fragment link then goes nowhere. */
  navigate = (id: string, event?: Event) => {
    event?.preventDefault()
    this.screen = id
  }

  /** Reads the direction at the shell, and again each time a `dir` attribute changes. */
  watchDirection = part(() => ({
    element: element => {
      const read = () => {
        if (!this.isDestroying && isRTL(element) !== this.rtl) this.rtl = !this.rtl
      }
      // Not during this render, which has read `rtl` already.
      queueMicrotask(read)
      const observer = new MutationObserver(read)
      observer.observe(element.ownerDocument.documentElement, {
        attributes: true,
        attributeFilter: ['dir'],
        subtree: true,
      })
      return () => observer.disconnect()
    },
  }))

  <template>
    <SidebarProvider {{this.watchDirection}} as |sidebar|>
      <AppShell @layout="alt" @fullscreen={{true}} as |shell|>
        <shell.Sidebar @material={{true}}>
          <AppSidebar
            @sidebar={{sidebar}}
            @side={{if this.rtl "right" "left"}}
            @current={{this.screen}}
            @onNavigate={{this.navigate}}
          />
        </shell.Sidebar>
        <shell.Header class="gap-2 px-3">
          <SiteHeader
            @sidebar={{sidebar}}
            @hasToolbar={{shell.hasToolbar}}
            @title={{this.current.title}}
            @onNavigate={{this.navigate}}
          />
        </shell.Header>
        {{! On a screen with a system rail, the trigger goes to the rail. The header then hides it. }}
        <shell.Toolbar><sidebar.Trigger /></shell.Toolbar>
        <shell.Main>
          <Page as |page|>
            <page.Header>
              <page.Title>{{this.current.title}}</page.Title>
              <page.Description>{{this.current.description}}</page.Description>
              {{#if this.current.action}}
                <page.Actions>
                  <ShellToolbarItems>
                    <Button @size="sm" class="max-md:h-11">
                      <Icon @icon={{Plus}} />
                      {{this.current.action}}
                    </Button>
                  </ShellToolbarItems>
                </page.Actions>
              {{/if}}
            </page.Header>
            <page.Body>
              {{#if this.current.empty}}
                <EmptyScreen
                  @title={{this.current.empty.title}}
                  @description={{this.current.empty.description}}
                />
              {{else if (is this.screen "shipments")}}
                <ShipmentsScreen />
              {{else}}
                <OverviewScreen />
              {{/if}}
            </page.Body>
          </Page>
        </shell.Main>
      </AppShell>
    </SidebarProvider>
  </template>
}
