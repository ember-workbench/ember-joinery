import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon, type SidebarBlockParams, type SidebarSide } from '@ember-joinery/ember'
import { NAV } from './data.ts'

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
 * The sidebar, below the shell's header: two groups of links. It slides off the screen, and on
 * a phone it is a sheet. A link shows its screen and closes the sheet.
 */
const AppSidebar: TOC<AppSidebarSignature> = <template>
  {{! The shell's sidebar region is the material, so the panel itself draws no background. }}
  <@sidebar.Sidebar
    @collapsible="offcanvas"
    @side={{@side}}
    class="[&>[data-slot=sidebar-inner]]:bg-transparent"
  >
    <@sidebar.Content>
      {{#each NAV as |group|}}
        <@sidebar.Group>
          <@sidebar.GroupLabel>{{group.label}}</@sidebar.GroupLabel>
          <@sidebar.GroupContent>
            <@sidebar.Menu>
              {{#each group.items as |item|}}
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
      {{/each}}
    </@sidebar.Content>
  </@sidebar.Sidebar>
</template>

export default AppSidebar
