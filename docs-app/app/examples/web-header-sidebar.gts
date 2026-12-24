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
import AppSidebar from './web-header-sidebar/app-sidebar.gts'
import EmptyScreen from './web-header-sidebar/empty-screen.gts'
import InvoiceDetails from './web-header-sidebar/invoice-details.gts'
import InvoicesScreen from './web-header-sidebar/invoices-screen.gts'
import SiteHeader from './web-header-sidebar/site-header.gts'
import { INVOICES, SCREENS, type Invoice, type Screen } from './web-header-sidebar/data.ts'

/**
 * The header across the top, over the sidebar. The `SidebarProvider` goes round the `AppShell`,
 * so the header can hold the trigger. The shell is fullscreen: only the content scrolls, below
 * the header. The aside shows from `xl`.
 */
export default class WebHeaderSidebar extends Component {
  /** The screen that shows: a key of `SCREENS`. An app with a router has routes instead. */
  @tracked screen = 'invoices'

  /** The text in the global search, which filters the invoices. */
  @tracked query = ''

  /** The invoice the aside shows. */
  @tracked selected: Invoice = INVOICES[0]!

  /** Whether the text runs right to left. The Sidebar's `@side` is physical, so it needs this. */
  @tracked rtl = false

  get current(): Screen {
    return SCREENS[this.screen]!
  }

  get invoices(): Invoice[] {
    const query = this.query.trim().toLowerCase()
    return INVOICES.filter(invoice =>
      `${invoice.id} ${invoice.customer}`.toLowerCase().includes(query),
    )
  }

  /** Shows a screen. A link gives its click, and the fragment link then goes nowhere. */
  navigate = (id: string, event?: Event) => {
    event?.preventDefault()
    this.screen = id
  }

  search = (query: string) => (this.query = query)

  select = (invoice: Invoice) => (this.selected = invoice)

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
      <AppShell @fullscreen={{true}} as |shell|>
        <shell.Header class="gap-1 px-3">
          <SiteHeader
            @sidebar={{sidebar}}
            @onSearch={{this.search}}
            @onNavigate={{this.navigate}}
            @hasToolbar={{shell.hasToolbar}}
          />
        </shell.Header>
        {{! With a rail, the sidebar trigger is in it, and New invoice goes to it too. }}
        <shell.Toolbar><sidebar.Trigger /></shell.Toolbar>
        <shell.Sidebar @material={{true}}>
          <AppSidebar
            @sidebar={{sidebar}}
            @side={{if this.rtl "right" "left"}}
            @current={{this.screen}}
            @onNavigate={{this.navigate}}
          />
        </shell.Sidebar>
        <shell.Main>
          <Page as |page|>
            <page.Header>
              <page.Title>{{this.current.title}}</page.Title>
              <page.Description>{{this.current.description}}</page.Description>
              {{#unless this.current.empty}}
                <page.Actions>
                  <ShellToolbarItems>
                    <Button @size="sm" class="max-md:h-11">
                      <Icon @icon={{Plus}} />
                      New invoice
                    </Button>
                  </ShellToolbarItems>
                </page.Actions>
              {{/unless}}
            </page.Header>
            <page.Body>
              {{#if this.current.empty}}
                <EmptyScreen
                  @title={{this.current.empty.title}}
                  @description={{this.current.empty.description}}
                />
              {{else}}
                <InvoicesScreen
                  @invoices={{this.invoices}}
                  @selected={{this.selected}}
                  @onSelect={{this.select}}
                />
              {{/if}}
            </page.Body>
          </Page>
        </shell.Main>
        {{#unless this.current.empty}}
          <shell.Aside
            @label="Invoice details"
            @material={{true}}
            class="w-80 border-s max-xl:hidden"
          >
            <InvoiceDetails @invoice={{this.selected}} />
          </shell.Aside>
        {{/unless}}
      </AppShell>
    </SidebarProvider>
  </template>
}
