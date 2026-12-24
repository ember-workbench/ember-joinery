import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Warehouse } from 'lucide'
import { Icon, type SidebarBlockParams, type SidebarSide } from '@ember-joinery/ember'
import { NAV, PRODUCT } from './data.ts'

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
 * The app's navigation: a small sidebar that slides off the screen. On a phone it is a sheet.
 * A link shows its screen and closes the sheet.
 */
const AppSidebar: TOC<AppSidebarSignature> = <template>
  <@sidebar.Sidebar @collapsible="offcanvas" @side={{@side}}>
    <@sidebar.Header>
      <span class="flex items-center gap-2 px-2 py-1.5 text-sm font-semibold">
        <Icon @icon={{Warehouse}} class="size-4" />
        {{PRODUCT}}
      </span>
    </@sidebar.Header>
    <@sidebar.Content>
      <@sidebar.Group>
        <@sidebar.GroupContent>
          <@sidebar.Menu>
            {{#each NAV as |item|}}
              <@sidebar.MenuItem>
                <@sidebar.MenuButton
                  @as="a"
                  href="#"
                  class="max-md:h-11"
                  @isActive={{is item.id @current}}
                  aria-current={{current item.id @current}}
                  {{on "click" (fn @onNavigate item.id)}}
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
    </@sidebar.Content>
  </@sidebar.Sidebar>
</template>

export default AppSidebar
