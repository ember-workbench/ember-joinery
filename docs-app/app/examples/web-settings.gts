import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ArrowLeft, ChevronRight } from 'lucide'
import { AppShell, Button, Icon, Page } from '@ember-joinery/ember'
import Account from './web-settings/account.gts'
import Billing from './web-settings/billing.gts'
import Notifications from './web-settings/notifications.gts'
import Profile from './web-settings/profile.gts'
import Team from './web-settings/team.gts'
import { SECTIONS, type SectionId } from './web-settings/data.ts'

const PAGES = {
  profile: Profile,
  account: Account,
  notifications: Notifications,
  billing: Billing,
  team: Team,
}

export default class WebSettings extends Component {
  /** The sub-page that shows. In an app, the router holds this. */
  @tracked current: SectionId = 'profile'

  /**
   * Phone only: whether the user picked a sub-page from the list. Without it, a phone shows
   * the list. A wide window shows the list and the page together, and does not read this.
   */
  @tracked picked = false

  get section() {
    return SECTIONS.find(section => section.id === this.current)!
  }

  get Current() {
    return PAGES[this.current]
  }

  isCurrent = (id: SectionId): boolean => id === this.current

  pick = (id: SectionId, event: Event): void => {
    event.preventDefault()
    this.current = id
    this.picked = true
  }

  back = (): void => {
    this.picked = false
  }

  <template>
    <AppShell as |shell|>
      <shell.Header class="justify-between gap-4 px-4">
        <span class="text-sm font-semibold">Fernbank</span>
        <a
          href="#"
          class="flex min-h-11 items-center gap-1.5 text-sm font-medium text-foreground underline-offset-4 hover:underline"
        >
          <Icon @icon={{ArrowLeft}} class="jn-rtl-flip size-4" />
          Back to app
        </a>
      </shell.Header>

      <shell.Sidebar
        @label="Settings"
        @material={{true}}
        class="{{if this.picked 'max-md:hidden'}}
          h-full p-2 max-md:col-span-full md:w-56 md:border-e border-border md:p-3"
      >
        {{! Phone only: the list is a screen, so it has the title. }}
        <h1 class="m-0 px-3 py-2 text-lg font-semibold md:hidden">Settings</h1>
        <ul class="m-0 flex list-none flex-col gap-1 p-0">
          {{#each SECTIONS as |section|}}
            <li>
              <a
                href="#"
                aria-current={{if (this.isCurrent section.id) "page"}}
                class="flex min-h-11 items-center gap-3 rounded-md px-3 text-sm font-medium text-foreground no-underline hover:bg-accent md:min-h-9 md:aria-[current=page]:bg-accent"
                {{on "click" (fn this.pick section.id)}}
              >
                <Icon @icon={{section.icon}} class="size-4" />
                <span class="flex-1">{{section.label}}</span>
                <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 md:hidden" />
              </a>
            </li>
          {{/each}}
        </ul>
      </shell.Sidebar>

      <shell.Main class="{{unless this.picked 'max-md:hidden'}}">
        <Page @variant="settings" as |page|>
          <page.Header>
            <page.Nav class="md:hidden">
              <Button
                @variant="ghost"
                @size="icon"
                @name="back"
                class="size-11"
                aria-label="All settings"
                {{on "click" this.back}}
              >
                <Icon @icon={{ArrowLeft}} class="jn-rtl-flip" />
              </Button>
            </page.Nav>
            <page.Title>{{this.section.label}}</page.Title>
            <page.Description>{{this.section.description}}</page.Description>
            <page.Actions>
              <Button type="button">Save changes</Button>
            </page.Actions>
          </page.Header>
          <page.Body>
            <this.Current />
          </page.Body>
        </Page>
      </shell.Main>
    </AppShell>
  </template>
}
