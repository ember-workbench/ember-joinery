import Component from '@glimmer/component'
import { service } from '@ember/service'
import type RouterService from '@ember/routing/router-service'
import { LayoutGrid } from 'lucide'
import { Button, DropdownMenu, Icon } from '@ember-joinery/ember'
import { demo, shellGroups } from './shells.ts'

/**
 * The demo's switcher: a button in the corner of every screen, with a menu of the guide's
 * shells by family, the dashboard, and glass for them all. Each shell is a route of its own
 * (/shells/<name>), so its address can be shared.
 */
export default class ShellSwitcher extends Component {
  @service declare router: RouterService

  groups = shellGroups()

  get glass(): boolean {
    return demo.glass
  }

  setGlass = (checked: boolean): void => {
    demo.glass = checked
  }

  /** The shell the demo shows, or `undefined` on the dashboard. */
  get current(): string | undefined {
    const route = this.router.currentRoute
    return route?.name === 'shell' ? (route.params?.['name'] as string | undefined) : undefined
  }

  isCurrent = (name: string): boolean => this.current === name

  shellHref = (name: string): string => this.router.urlFor('shell', name)

  get dashboardHref(): string {
    return this.router.urlFor('index')
  }

  <template>
    <div class="fixed end-4 bottom-4 z-40" data-demo-shell-switcher>
      <DropdownMenu @name="shells" as |menu|>
        <Button @variant="outline" @size="sm" class="shadow-md" {{menu.trigger}}>
          <Icon @icon={{LayoutGrid}} />
          Shells
        </Button>
        <menu.Content class="max-h-[70vh] w-56 overflow-y-auto" @align="end" @side="top">
          <menu.Group>
            <menu.LinkItem
              @href={{this.dashboardHref}}
              aria-current={{if this.current undefined "page"}}
            >Dashboard</menu.LinkItem>
            <menu.CheckboxItem
              @checked={{this.glass}}
              @onCheckedChange={{this.setGlass}}
            >Glass</menu.CheckboxItem>
          </menu.Group>
          {{#each this.groups as |group|}}
            <menu.Separator />
            <menu.Group>
              <menu.Label>{{group.family}}</menu.Label>
              {{#each group.shells as |shell|}}
                <menu.LinkItem
                  @href={{this.shellHref shell.name}}
                  aria-current={{if (this.isCurrent shell.name) "page"}}
                >{{shell.title}}</menu.LinkItem>
              {{/each}}
            </menu.Group>
          {{/each}}
        </menu.Content>
      </DropdownMenu>
    </div>
  </template>
}
