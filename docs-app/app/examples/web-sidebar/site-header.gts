import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Bell, Search } from 'lucide'
import {
  Breadcrumb,
  Button,
  Command,
  CommandDialog,
  Icon,
  Separator,
  type SidebarBlockParams,
} from '@ember-joinery/ember'
import { DESTINATIONS, PRODUCT } from './data.ts'

export interface SiteHeaderSignature {
  Args: {
    /** What the page's `SidebarProvider` yields. */
    sidebar: SidebarBlockParams
    /** Whether the app has a rail. The trigger is in the rail then, so the header hides it. */
    hasToolbar: boolean
    /** The title of the screen that shows. */
    title: string
    /** Shows a screen. It gets the click, to stop the link. */
    onNavigate: (id: string, event?: Event) => void
  }
}

/**
 * The content of the shell's header: the sidebar's trigger, a breadcrumb, the search (a button
 * or ⌘K opens it) and the notifications.
 */
export default class SiteHeader extends Component<SiteHeaderSignature> {
  @tracked searchOpen = false

  setSearchOpen = (open: boolean) => (this.searchOpen = open)

  go = (id: string) => {
    this.searchOpen = false
    this.args.onNavigate(id)
  }

  <template>
    {{#unless @hasToolbar}}
      <@sidebar.Trigger class="max-md:size-11" />
      <Separator @orientation="vertical" class="mx-1 data-[orientation=vertical]:h-4" />
    {{/unless}}
    <Breadcrumb class="min-w-0 flex-1" as |crumbs|>
      <crumbs.List>
        <crumbs.Item class="max-md:hidden">
          <crumbs.Link href="#" {{on "click" (fn @onNavigate "overview")}}>{{PRODUCT}}</crumbs.Link>
        </crumbs.Item>
        <crumbs.Separator class="max-md:hidden" />
        <crumbs.Item>
          <crumbs.Page>{{@title}}</crumbs.Page>
        </crumbs.Item>
      </crumbs.List>
    </Breadcrumb>
    <Button
      @variant="outline"
      @size="sm"
      class="max-md:size-11 max-md:px-0"
      data-search
      aria-keyshortcuts="Meta+K Control+K"
      {{on "click" (fn this.setSearchOpen true)}}
    >
      <Icon @icon={{Search}} />
      <span class="max-md:sr-only">Search</span>
      <span class="text-xs text-muted-foreground max-md:hidden">⌘K</span>
    </Button>
    <Button @variant="ghost" @size="icon-sm" class="max-md:size-11" aria-label="Notifications">
      <Icon @icon={{Bell}} />
    </Button>
    <CommandDialog @open={{this.searchOpen}} @onOpenChange={{this.setSearchOpen}} @hotkey="mod+k">
      <Command as |c|>
        <c.Input placeholder="Search for a screen..." />
        <c.List>
          <c.Empty>No results found.</c.Empty>
          <c.Group @heading="Go to">
            {{#each DESTINATIONS as |destination|}}
              <c.Item @onSelect={{fn this.go destination.id}}>{{destination.title}}</c.Item>
            {{/each}}
          </c.Group>
        </c.List>
      </Command>
    </CommandDialog>
  </template>
}
