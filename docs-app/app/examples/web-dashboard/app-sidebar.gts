import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronsUpDown, Radar } from 'lucide'
import {
  Avatar,
  DropdownMenu,
  Icon,
  type SidebarBlockParams,
  type SidebarSide,
} from '@ember-joinery/ember'
import { NAV, PRODUCT, USER } from './data.ts'

const isFirst = (group: number, item: number) => group === 0 && item === 0
const current = (group: number, item: number) => (isFirst(group, item) ? 'page' : undefined)

export interface AppSidebarSignature {
  Args: {
    /** What the page's `SidebarProvider` yields. */
    sidebar: SidebarBlockParams
    /** The side of the screen: `right` where the text runs right to left. */
    side: SidebarSide
  }
}

/**
 * The sidebar: the product, the navigation, the user menu and a rail. The shell has one screen,
 * so the first link is the current page. A link closes the phone's sheet.
 */
const AppSidebar: TOC<AppSidebarSignature> = <template>
  {{! The shell's sidebar region is the material, so the panel itself draws no background. }}
  <@sidebar.Sidebar
    @collapsible="icon"
    @side={{@side}}
    class="[&>[data-slot=sidebar-inner]]:bg-transparent"
  >
    <@sidebar.Header>
      <@sidebar.Menu>
        <@sidebar.MenuItem>
          <@sidebar.MenuButton @as="a" href="#" @size="lg">
            <span
              class="flex aspect-square size-8 items-center justify-center rounded-lg bg-sidebar-primary text-sidebar-primary-foreground"
            >
              <Icon @icon={{Radar}} class="size-4" />
            </span>
            <span class="grid flex-1 text-start text-sm leading-tight">
              <span class="truncate font-medium">{{PRODUCT}}</span>
              <span class="truncate text-xs">Analytics</span>
            </span>
          </@sidebar.MenuButton>
        </@sidebar.MenuItem>
      </@sidebar.Menu>
    </@sidebar.Header>

    <@sidebar.Content>
      {{#each NAV as |group groupIndex|}}
        <@sidebar.Group>
          <@sidebar.GroupLabel>{{group.label}}</@sidebar.GroupLabel>
          <@sidebar.GroupContent>
            <@sidebar.Menu>
              {{#each group.items as |item itemIndex|}}
                <@sidebar.MenuItem>
                  <@sidebar.MenuButton
                    @as="a"
                    href="#"
                    class="max-md:h-11"
                    @tooltip={{item.title}}
                    @isActive={{isFirst groupIndex itemIndex}}
                    aria-current={{current groupIndex itemIndex}}
                    {{on "click" (fn @sidebar.setOpenMobile false)}}
                  >
                    <Icon @icon={{item.icon}} />
                    <span>{{item.title}}</span>
                  </@sidebar.MenuButton>
                </@sidebar.MenuItem>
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
                <m.Item>Account</m.Item>
                <m.Item>Billing</m.Item>
              </m.Group>
              <m.Separator />
              <m.Item>Log out</m.Item>
            </m.Content>
          </DropdownMenu>
        </@sidebar.MenuItem>
      </@sidebar.Menu>
    </@sidebar.Footer>
    <@sidebar.Rail />
  </@sidebar.Sidebar>
</template>

export default AppSidebar
