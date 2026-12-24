import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { PanelTop } from 'lucide'
import { Button, Icon, SidebarProvider } from '@ember-joinery/ember'
import { COLLECTIONS, PRODUCT, SECTIONS, type Screen } from './data.ts'

const is = (a: Screen, b: Screen) => a === b
const current = (a: Screen, b: Screen) => (a === b ? 'page' : undefined)

export interface SectionSidebarSignature {
  Args: {
    /** The screen that shows. */
    current: Screen
    /** Shows a screen. It gets the click, to stop the link. */
    onNavigate: (screen: Screen, event: Event) => void
    /** Goes back to the tab bar. */
    onTabBar: () => void
  }
}

/**
 * The sidebar that replaces the tab bar: the same sections, then the collections. The shell's
 * sidebar region is the material, so the panel has no fill. The panel is always open
 * (`@collapsible="none"`): the button in its header goes back to the tab bar.
 */
const SectionSidebar: TOC<SectionSidebarSignature> = <template>
  {{! An app removes "@cookieName": it stops the guide's previews from sharing their state. }}
  <SidebarProvider @cookieName={{false}} class="h-full min-h-0" as |sidebar|>
    <sidebar.Sidebar @collapsible="none" class="bg-transparent">
      <sidebar.Header class="flex-row items-center justify-between ps-4">
        <span class="text-base font-semibold">{{PRODUCT}}</span>
        <Button
          @name="show-tab-bar"
          @variant="ghost"
          @size="icon"
          class="size-11"
          aria-label="Show tab bar"
          {{on "click" @onTabBar}}
        >
          <Icon @icon={{PanelTop}} />
        </Button>
      </sidebar.Header>
      <sidebar.Content>
        <sidebar.Group>
          <sidebar.GroupContent>
            <sidebar.Menu>
              {{#each SECTIONS as |entry|}}
                <sidebar.MenuItem>
                  <sidebar.MenuButton
                    @as="a"
                    href="#"
                    class="h-11"
                    @isActive={{is entry @current}}
                    aria-current={{current entry @current}}
                    {{on "click" (fn @onNavigate entry)}}
                  >
                    <Icon @icon={{entry.icon}} />
                    <span>{{entry.title}}</span>
                  </sidebar.MenuButton>
                </sidebar.MenuItem>
              {{/each}}
            </sidebar.Menu>
          </sidebar.GroupContent>
        </sidebar.Group>
        <sidebar.Group>
          <sidebar.GroupLabel>Collections</sidebar.GroupLabel>
          <sidebar.GroupContent>
            <sidebar.Menu>
              {{#each COLLECTIONS as |collection|}}
                <sidebar.MenuItem>
                  <sidebar.MenuButton
                    @as="a"
                    href="#"
                    class="h-11"
                    @isActive={{is collection @current}}
                    aria-current={{current collection @current}}
                    {{on "click" (fn @onNavigate collection)}}
                  >
                    <Icon @icon={{collection.icon}} />
                    <span>{{collection.title}}</span>
                  </sidebar.MenuButton>
                </sidebar.MenuItem>
              {{/each}}
            </sidebar.Menu>
          </sidebar.GroupContent>
        </sidebar.Group>
      </sidebar.Content>
    </sidebar.Sidebar>
  </SidebarProvider>
</template>

export default SectionSidebar
