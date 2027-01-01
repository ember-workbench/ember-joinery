import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Menu, Sprout } from 'lucide'
import {
  Avatar,
  Button,
  DropdownMenu,
  Icon,
  Sheet,
  navigationMenuTriggerStyle,
  type AppShellParts,
  type SheetSide,
} from '@ember-joinery/ember'
import { LINKS, PRODUCT, USER } from './data.ts'

const current = (id: string, screen: string) => (id === screen ? 'page' : undefined)

// A link of the row has the look of a Navigation Menu trigger.
const LINK = `${navigationMenuTriggerStyle()} text-foreground no-underline aria-[current=page]:bg-accent aria-[current=page]:text-accent-foreground`

export interface SiteHeaderSignature {
  Args: {
    /** What the page's `AppShell` yields: its `Toolbar` gets the menu button on the Duo. */
    shell: AppShellParts
    /** The id of the screen that shows. */
    current: string
    /** The edge the phone's menu comes from: `right` where the text runs right to left. */
    side: SheetSide
    /** Shows a screen. It gets the click, to stop the link. */
    onNavigate: (id: string, event?: Event) => void
  }
}

/**
 * The content of the shell's header: the product name, the primary navigation and the user
 * menu. Below `md` the links move into a sheet, which a menu button opens.
 */
export default class SiteHeader extends Component<SiteHeaderSignature> {
  @tracked menuOpen = false

  setMenuOpen = (open: boolean) => (this.menuOpen = open)

  <template>
    <div class="mx-auto flex w-full max-w-6xl items-center gap-2 px-4 box-border">
      <Sheet @open={{this.menuOpen}} @onOpenChange={{this.setMenuOpen}} as |s|>
        {{! On a screen with a system rail, the menu button goes to the rail, not the header. }}
        <@shell.Toolbar>
          <Button @variant="ghost" @size="icon" aria-label="Open menu" {{s.trigger}}>
            <Icon @icon={{Menu}} />
          </Button>
        </@shell.Toolbar>
        {{#unless @shell.hasToolbar}}
          <Button
            @variant="ghost"
            @size="icon"
            class="-ms-2 size-11 md:hidden"
            aria-label="Open menu"
            {{s.trigger}}
          >
            <Icon @icon={{Menu}} />
          </Button>
        {{/unless}}
        <s.Content @side={{@side}} class="w-72">
          <s.Header>
            <s.Title>{{PRODUCT}}</s.Title>
            <s.Description>The sections of your studio.</s.Description>
          </s.Header>
          <nav aria-label="Primary" class="flex flex-col gap-1 px-2">
            {{#each LINKS as |link|}}
              <a
                href="#"
                aria-current={{current link.id @current}}
                class="flex min-h-11 items-center rounded-md px-3 text-sm font-medium text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent"
                {{on "click" (fn @onNavigate link.id)}}
                {{on "click" (fn this.setMenuOpen false)}}
              >{{link.title}}</a>
            {{/each}}
          </nav>
        </s.Content>
      </Sheet>
      <a
        href="#"
        class="flex items-center gap-2 rounded-md text-sm font-semibold text-foreground no-underline max-md:min-h-11"
        {{on "click" (fn @onNavigate "home")}}
      >
        <Icon @icon={{Sprout}} class="size-4" />
        {{PRODUCT}}
      </a>
      {{! eslint-disable-next-line ember/template-no-duplicate-landmark-elements -- The page shows only one of them at a time. }}
      <nav aria-label="Primary" class="ms-4 flex flex-1 items-center gap-1 max-md:hidden">
        {{#each LINKS as |link|}}
          <a
            href="#"
            aria-current={{current link.id @current}}
            class={{LINK}}
            {{on "click" (fn @onNavigate link.id)}}
          >{{link.title}}</a>
        {{/each}}
      </nav>
      <DropdownMenu as |m|>
        <Button
          @variant="ghost"
          @size="icon"
          class="ms-auto rounded-full max-md:size-11"
          {{m.trigger}}
        >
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
            <m.Item>Settings</m.Item>
          </m.Group>
          <m.Separator />
          <m.Item>Log out</m.Item>
        </m.Content>
      </DropdownMenu>
    </div>
  </template>
}
