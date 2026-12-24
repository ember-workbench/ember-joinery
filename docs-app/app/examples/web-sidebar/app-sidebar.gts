import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  Bell,
  ChevronRight,
  ChevronsUpDown,
  CircleUserRound,
  CreditCard,
  LogOut,
  Package,
} from 'lucide'
import {
  Avatar,
  Collapsible,
  DropdownMenu,
  Icon,
  type SidebarBlockParams,
  type SidebarSide,
} from '@ember-joinery/ember'
import { NAV, USER, WORKSPACES } from './data.ts'

const is = (a: string, b: string) => a === b
const current = (id: string, screen: string) => (id === screen ? 'page' : undefined)

export interface AppSidebarSignature {
  Args: {
    /** What the page's `SidebarProvider` yields. */
    sidebar: SidebarBlockParams
    /** The side of the screen: `right` where the text runs right to left. */
    side: SidebarSide
    /** The id of the screen that shows. */
    current: string
    /** Shows a screen. It gets the click, to stop the link. */
    onNavigate: (id: string, event?: Event) => void
  }
}

/**
 * The sidebar: a workspace switcher, the navigation, the user menu and a rail. A link shows its
 * screen and closes the phone's sheet.
 */
export default class AppSidebar extends Component<AppSidebarSignature> {
  @tracked workspace = WORKSPACES[0]!

  setWorkspace = (workspace: (typeof WORKSPACES)[number]) => (this.workspace = workspace)

  <template>
    {{! The shell's sidebar region is the material, so the panel itself draws no background. }}
    <@sidebar.Sidebar
      @collapsible="icon"
      @side={{@side}}
      class="[&>[data-slot=sidebar-inner]]:bg-transparent"
    >
      <@sidebar.Header>
        <@sidebar.Menu>
          <@sidebar.MenuItem>
            <DropdownMenu as |m|>
              <@sidebar.MenuButton
                @size="lg"
                class="data-[state=open]:bg-sidebar-accent data-[state=open]:text-sidebar-accent-foreground"
                {{m.trigger}}
              >
                <span
                  class="flex aspect-square size-8 items-center justify-center rounded-lg bg-sidebar-primary text-sidebar-primary-foreground"
                >
                  <Icon @icon={{Package}} class="size-4" />
                </span>
                <span class="grid flex-1 text-start text-sm leading-tight">
                  <span class="truncate font-medium">{{this.workspace.name}}</span>
                  <span class="truncate text-xs">{{this.workspace.plan}}</span>
                </span>
                <Icon @icon={{ChevronsUpDown}} class="ms-auto" />
              </@sidebar.MenuButton>
              <m.Content class="min-w-56 rounded-lg" @align="start" @sideOffset={{4}}>
                <m.Label class="text-xs text-muted-foreground">Workspaces</m.Label>
                {{#each WORKSPACES as |workspace|}}
                  <m.Item @onSelect={{fn this.setWorkspace workspace}}>{{workspace.name}}</m.Item>
                {{/each}}
              </m.Content>
            </DropdownMenu>
          </@sidebar.MenuItem>
        </@sidebar.Menu>
      </@sidebar.Header>

      <@sidebar.Content>
        {{#each NAV as |group|}}
          <@sidebar.Group>
            <@sidebar.GroupLabel>{{group.label}}</@sidebar.GroupLabel>
            <@sidebar.GroupContent>
              <@sidebar.Menu>
                {{#each group.items as |item|}}
                  {{#if item.items}}
                    {{! The Collapsible is the menu item, so the list holds only list items. }}
                    <Collapsible
                      @as="li"
                      class="group/collapsible"
                      @defaultOpen={{true}}
                      {{@sidebar.menuItem}}
                      as |c|
                    >
                      <@sidebar.MenuButton
                        @tooltip={{item.title}}
                        class="max-md:h-11"
                        {{c.trigger}}
                      >
                        <Icon @icon={{item.icon}} />
                        <span>{{item.title}}</span>
                        <Icon
                          @icon={{ChevronRight}}
                          class="ms-auto transition-transform group-data-[state=open]/collapsible:rotate-90 rtl:rotate-180 rtl:group-data-[state=open]/collapsible:rotate-90"
                        />
                      </@sidebar.MenuButton>
                      <c.Content>
                        <@sidebar.MenuSub>
                          {{#each item.items as |sub|}}
                            <@sidebar.MenuSubItem>
                              <@sidebar.MenuSubButton
                                href="#"
                                class="max-md:h-11"
                                @isActive={{is sub.id @current}}
                                aria-current={{current sub.id @current}}
                                {{on "click" (fn @onNavigate sub.id)}}
                                {{on "click" (fn @sidebar.setOpenMobile false)}}
                              >
                                <span>{{sub.title}}</span>
                              </@sidebar.MenuSubButton>
                            </@sidebar.MenuSubItem>
                          {{/each}}
                        </@sidebar.MenuSub>
                      </c.Content>
                    </Collapsible>
                  {{else}}
                    <@sidebar.MenuItem>
                      <@sidebar.MenuButton
                        @as="a"
                        href="#"
                        class="max-md:h-11"
                        @tooltip={{item.title}}
                        @isActive={{is item.id @current}}
                        aria-current={{current item.id @current}}
                        {{on "click" (fn @onNavigate item.id)}}
                        {{on "click" (fn @sidebar.setOpenMobile false)}}
                      >
                        <Icon @icon={{item.icon}} />
                        <span>{{item.title}}</span>
                      </@sidebar.MenuButton>
                    </@sidebar.MenuItem>
                  {{/if}}
                {{/each}}
              </@sidebar.Menu>
            </@sidebar.GroupContent>
          </@sidebar.Group>
        {{/each}}
      </@sidebar.Content>

      <@sidebar.Footer>
        <@sidebar.Menu>
          <@sidebar.MenuItem>
            <DropdownMenu as |m|>
              <@sidebar.MenuButton
                @size="lg"
                class="data-[state=open]:bg-sidebar-accent data-[state=open]:text-sidebar-accent-foreground"
                {{m.trigger}}
              >
                <Avatar class="size-8 rounded-lg" as |avatar|>
                  <avatar.Fallback class="rounded-lg bg-primary text-primary-foreground">
                    {{USER.initials}}
                  </avatar.Fallback>
                </Avatar>
                <span class="grid flex-1 text-start text-sm leading-tight">
                  <span class="truncate font-medium">{{USER.name}}</span>
                  <span class="truncate text-xs">{{USER.email}}</span>
                </span>
                <Icon @icon={{ChevronsUpDown}} class="ms-auto size-4" />
              </@sidebar.MenuButton>
              <m.Content class="min-w-56 rounded-lg" @side="top" @align="start" @sideOffset={{4}}>
                <m.Group>
                  <m.Item><Icon @icon={{CircleUserRound}} />Account</m.Item>
                  <m.Item><Icon @icon={{CreditCard}} />Billing</m.Item>
                  <m.Item><Icon @icon={{Bell}} />Notifications</m.Item>
                </m.Group>
                <m.Separator />
                <m.Item><Icon @icon={{LogOut}} />Log out</m.Item>
              </m.Content>
            </DropdownMenu>
          </@sidebar.MenuItem>
        </@sidebar.Menu>
      </@sidebar.Footer>
      <@sidebar.Rail />
    </@sidebar.Sidebar>
  </template>
}
