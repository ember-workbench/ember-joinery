import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Receipt, Search, X } from 'lucide'
import {
  Avatar,
  Button,
  DropdownMenu,
  Icon,
  Input,
  type SidebarBlockParams,
} from '@ember-joinery/ember'
import { PRODUCT, USER } from './data.ts'

export interface SiteHeaderSignature {
  Args: {
    /** What the page's `SidebarProvider` yields. */
    sidebar: SidebarBlockParams
    /** Called with the text of the search field each time it changes. */
    onSearch: (query: string) => void
    /** Shows a screen. It gets the click, to stop the link. */
    onNavigate: (id: string, event?: Event) => void
    /** Whether the shell has a rail. The sidebar's trigger is then in the rail. */
    hasToolbar?: boolean
  }
}

/**
 * The content of the shell's header: the sidebar's trigger, the product name, the global search
 * and the user menu. Below `md` a button stands in for the search field, and shows it in the
 * place of the product name.
 */
export default class SiteHeader extends Component<SiteHeaderSignature> {
  /** Whether the phone layout shows the search field. */
  @tracked searching = false

  toggleSearch = () => (this.searching = !this.searching)

  <template>
    {{#unless @hasToolbar}}<@sidebar.Trigger class="max-md:size-11" />{{/unless}}
    <a
      href="#"
      class="{{if this.searching 'max-md:hidden'}}
        flex items-center gap-2 rounded-md px-1 text-sm font-semibold text-foreground no-underline max-md:min-h-11"
      {{on "click" (fn @onNavigate "invoices")}}
    >
      <Icon @icon={{Receipt}} class="size-4" />
      {{PRODUCT}}
    </a>
    <div class="flex min-w-0 flex-1 justify-center px-2">
      <Input
        @name="search"
        @onValueChange={{@onSearch}}
        type="search"
        aria-label="Search"
        placeholder="Search invoices and customers"
        class="{{if this.searching 'max-md:h-11' 'max-md:hidden'}} w-full md:max-w-md"
      />
    </div>
    <Button
      @variant="ghost"
      @size="icon"
      class="size-11 md:hidden"
      aria-label={{if this.searching "Close search" "Search"}}
      aria-expanded={{if this.searching "true" "false"}}
      data-search-toggle
      {{on "click" this.toggleSearch}}
    >
      <Icon @icon={{if this.searching X Search}} />
    </Button>
    <DropdownMenu as |m|>
      <Button @variant="ghost" @size="icon" class="rounded-full max-md:size-11" {{m.trigger}}>
        <Avatar class="size-8" as |avatar|>
          <avatar.Fallback class="bg-primary text-primary-foreground">
            {{USER.initials}}
          </avatar.Fallback>
        </Avatar>
        <span class="sr-only">{{USER.name}}, account menu</span>
      </Button>
      <m.Content class="min-w-56" @align="end">
        <m.Label class="font-normal">
          <span class="block text-sm font-medium">{{USER.name}}</span>
          <span class="block text-xs text-muted-foreground">{{USER.email}}</span>
        </m.Label>
        <m.Separator />
        <m.Group>
          <m.Item>Profile</m.Item>
          <m.Item>Billing</m.Item>
        </m.Group>
        <m.Separator />
        <m.Item>Log out</m.Item>
      </m.Content>
    </DropdownMenu>
  </template>
}
