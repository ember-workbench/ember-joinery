import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { Inbox, Plus } from 'lucide'
import {
  AppShell,
  Button,
  Empty,
  Icon,
  Inspector,
  Page,
  ShellToolbarItems,
  SidebarProvider,
} from '@ember-joinery/ember'
import { isRTL } from '@ember-joinery/primitives/direction'
import { part } from '@ember-joinery/primitives/part'
import AppSidebar from './web-aside/app-sidebar.gts'
import OrderProperties from './web-aside/order-properties.gts'
import OrdersTable from './web-aside/orders-table.gts'
import { NAV, ORDERS, type Order } from './web-aside/data.ts'

const is = (a: string, b: string) => a === b

/**
 * Content with an inspector at the end. A small sidebar holds the app's navigation, the content
 * is a `Page` with a table, and the `Inspector` shows the properties of the selected row. In a
 * narrow layout the inspector is a sheet, and the sidebar is a sheet too.
 */
export default class WebAside extends Component {
  /** The screen that shows: an id of `NAV`. An app with a router has routes instead. */
  @tracked screen = 'orders'

  /** The order that the inspector shows. */
  @tracked selected: Order = ORDERS[0]!

  /** The statuses that the user changed, by the id of the order. */
  @tracked statuses: Record<string, string> = {}

  /** Whether the text runs right to left. The Sidebar's `@side` is physical, so it needs this. */
  @tracked rtl = false

  get title(): string {
    return NAV.find(item => item.id === this.screen)!.title
  }

  statusOf = (order: Order) => this.statuses[order.id] ?? order.status

  setStatus = (order: Order, status: string) => {
    this.statuses = { ...this.statuses, [order.id]: status }
  }

  /** Shows a screen. A link gives its click, and the fragment link then goes nowhere. */
  navigate = (id: string, event?: Event) => {
    event?.preventDefault()
    this.screen = id
  }

  /** Selects an order and opens the inspector: the pane, or the sheet in a narrow layout. */
  select = (setOpen: (open: boolean) => void, order: Order) => {
    this.selected = order
    setOpen(true)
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
    <SidebarProvider
      @cookieName={{false}}
      style="--sidebar-width: 13rem"
      {{this.watchDirection}}
      as |sidebar|
    >
      <AppShell @layout="alt" @fullscreen={{true}} as |shell|>
        <shell.Sidebar @material={{true}}>
          <AppSidebar
            @sidebar={{sidebar}}
            @side={{if this.rtl "right" "left"}}
            @current={{this.screen}}
            @onNavigate={{this.navigate}}
          />
        </shell.Sidebar>
        <shell.Main>
          <Inspector @name="order" @cookieName={{false}} @compactBreakpoint={{640}} as |inspector|>
            <inspector.Content>
              <Page as |page|>
                {{! The sticky header is the shell's bar: a material that the table scrolls under. }}
                <page.Header @sticky={{true}} class="pt-[calc(1rem+var(--jn-safe-top))]">
                  {{! With a rail, the triggers are in it, and the main action goes to it too. }}
                  <shell.Toolbar>
                    <sidebar.Trigger />
                    {{#if (is this.screen "orders")}}
                      <inspector.Trigger @label="Toggle the details" />
                    {{/if}}
                  </shell.Toolbar>
                  {{#unless shell.hasToolbar}}
                    <page.Nav><sidebar.Trigger class="max-md:size-11" /></page.Nav>
                  {{/unless}}
                  <page.Title>{{this.title}}</page.Title>
                  {{#if (is this.screen "orders")}}
                    <page.Description>Purchase orders from the last 30 days.</page.Description>
                    <page.Actions>
                      <ShellToolbarItems>
                        <Button @size="sm" class="max-md:h-11">
                          <Icon @icon={{Plus}} />
                          New order
                        </Button>
                      </ShellToolbarItems>
                      {{#unless shell.hasToolbar}}
                        <inspector.Trigger @label="Toggle the details" class="max-md:size-11" />
                      {{/unless}}
                    </page.Actions>
                  {{/if}}
                </page.Header>
                <page.Body>
                  {{#if (is this.screen "orders")}}
                    <OrdersTable
                      @orders={{ORDERS}}
                      @selected={{this.selected}}
                      @statusOf={{this.statusOf}}
                      @onSelect={{fn this.select inspector.setOpen}}
                    />
                  {{else}}
                    <Empty class="border border-dashed" as |e|>
                      <e.Header>
                        <e.Media @variant="icon"><Icon @icon={{Inbox}} /></e.Media>
                        <e.Title>No {{this.title}} yet</e.Title>
                        <e.Description>This screen has no content in the sample app.</e.Description>
                      </e.Header>
                    </Empty>
                  {{/if}}
                </page.Body>
              </Page>
            </inspector.Content>
            {{#if (is this.screen "orders")}}
              <inspector.Pane @label="Order details" @material={{true}} as |pane|>
                <pane.Header><pane.Title>{{this.selected.id}}</pane.Title></pane.Header>
                <pane.Body>
                  <OrderProperties
                    @order={{this.selected}}
                    @status={{this.statusOf this.selected}}
                    @onStatus={{this.setStatus}}
                  />
                </pane.Body>
              </inspector.Pane>
            {{/if}}
          </Inspector>
        </shell.Main>
      </AppShell>
    </SidebarProvider>
  </template>
}
