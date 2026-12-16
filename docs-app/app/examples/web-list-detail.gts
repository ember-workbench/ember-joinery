import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { Inbox, UserPlus } from 'lucide'
import {
  AppShell,
  Button,
  Empty,
  Icon,
  ShellToolbarItems,
  SidebarProvider,
  SplitView,
} from '@ember-joinery/ember'
import { isRTL } from '@ember-joinery/primitives/direction'
import { part } from '@ember-joinery/primitives/part'
import AppSidebar from './web-list-detail/app-sidebar.gts'
import ContactDetail from './web-list-detail/contact-detail.gts'
import ContactList from './web-list-detail/contact-list.gts'
import { CONTACTS, NAV, type Contact } from './web-list-detail/data.ts'

const is = (a: string, b: string) => a === b

/**
 * A list and a detail. A small sidebar holds the app's navigation, and the content is a
 * `SplitView` of two columns: the contacts, and the contact that the user picked. A narrow view
 * shows one column at a time, and the sidebar is a sheet.
 */
export default class WebListDetail extends Component {
  /** The screen that shows: an id of `NAV`. An app with a router has routes instead. */
  @tracked screen = 'contacts'

  /** The text in the search field, which filters the contacts. */
  @tracked query = ''

  /** The contact that the detail shows. */
  @tracked selected: Contact = CONTACTS[0]!

  /** Whether the text runs right to left. The Sidebar's `@side` is physical, so it needs this. */
  @tracked rtl = false

  get title(): string {
    return NAV.find(item => item.id === this.screen)!.title
  }

  get contacts(): Contact[] {
    const query = this.query.trim().toLowerCase()
    return CONTACTS.filter(contact =>
      `${contact.name} ${contact.company}`.toLowerCase().includes(query),
    )
  }

  /** Shows a screen. A link gives its click, and the fragment link then goes nowhere. */
  navigate = (id: string, event?: Event) => {
    event?.preventDefault()
    this.screen = id
  }

  search = (query: string) => (this.query = query)

  /** Shows a contact. A compact view then goes from the list to the detail. */
  select = (show: (column: 'detail') => void, contact: Contact, event?: Event) => {
    event?.preventDefault()
    this.selected = contact
    show('detail')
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
        <shell.Header class="gap-2 px-3">
          {{#unless shell.hasToolbar}}<sidebar.Trigger class="max-md:size-11" />{{/unless}}
          <h1 class="m-0 flex-1 truncate text-sm font-semibold">{{this.title}}</h1>
          {{#if (is this.screen "contacts")}}
            <ShellToolbarItems>
              <Button @size="sm" class="max-md:size-11 max-md:px-0">
                <Icon @icon={{UserPlus}} />
                <span class="max-md:sr-only">Add contact</span>
              </Button>
            </ShellToolbarItems>
          {{/if}}
        </shell.Header>
        {{!
          On a screen with a system rail, the two toggles go to the rail, and Add contact goes
          there too. The header and the detail then hide the toggles.
        }}
        <shell.Toolbar><sidebar.Trigger /></shell.Toolbar>
        <shell.Main>
          {{#if (is this.screen "contacts")}}
            {{! The view fills its parent, so the parent has the height of the content. }}
            <div class="h-full">
              <SplitView
                @name="contacts"
                @cookieName={{false}}
                @compactBreakpoint={{640}}
                as |view|
              >
                <view.Sidebar @label="Contacts" @defaultWidth={{320}} @minWidth={{240}}>
                  <ContactList
                    @contacts={{this.contacts}}
                    @selected={{this.selected}}
                    @onSearch={{this.search}}
                    @onSelect={{fn this.select view.showColumn}}
                  />
                </view.Sidebar>
                <view.Toolbar><view.SidebarToggle @label="Toggle the list" /></view.Toolbar>
                <view.Detail @label="Contact">
                  <ContactDetail @contact={{this.selected}}>
                    <:nav>
                      {{#unless view.hasToolbar}}
                        <view.SidebarToggle @label="Toggle the list" class="max-md:size-11" />
                      {{/unless}}
                      <view.BackButton @label="Contacts" class="max-md:size-11" />
                    </:nav>
                  </ContactDetail>
                </view.Detail>
              </SplitView>
            </div>
          {{else}}
            <Empty class="m-6 border border-dashed" as |e|>
              <e.Header>
                <e.Media @variant="icon"><Icon @icon={{Inbox}} /></e.Media>
                <e.Title>No {{this.title}} yet</e.Title>
                <e.Description>This screen has no content in the sample app.</e.Description>
              </e.Header>
            </Empty>
          {{/if}}
        </shell.Main>
      </AppShell>
    </SidebarProvider>
  </template>
}
