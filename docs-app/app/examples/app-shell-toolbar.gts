import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Plus, RefreshCw } from 'lucide'
import {
  AppShell,
  Button,
  Icon,
  ShellToolbarItems,
  SidebarProvider,
  Switch,
} from '@ember-joinery/ember'

const POSTS = ['Lisbon', 'Kyoto', 'Oaxaca', 'Melbourne']

export default class AppShellToolbar extends Component {
  @tracked rail = true
  setRail = (on: boolean) => (this.rail = on)

  <template>
    {{!
    On the iPhone Duo outer screen, @toolbar="auto" (the default) gives the shell a rail at the
    right. This example forces it with "on", and the switch turns it off, so you can see both.
    The page writes its actions once, in ShellToolbarItems: in the rail when there is one, else
    in place.
  }}
    <label class="flex items-center gap-2 p-3 text-sm">
      <Switch @checked={{this.rail}} @onCheckedChange={{this.setRail}} />
      Rail
    </label>
    {{! The wrapper clips the skip link, which waits above the shell until it has focus. }}
    <div class="overflow-hidden">
      <SidebarProvider @cookieName={{false}} as |s|>
        <AppShell @toolbar={{if this.rail "on" "off"}} as |shell|>
          <shell.Header class="gap-2 px-3">
            {{#unless shell.hasToolbar}}<s.Trigger />{{/unless}}
            <span class="text-sm font-semibold">World Coffee Tour</span>
          </shell.Header>
          <shell.Toolbar><s.Trigger /></shell.Toolbar>
          <shell.Main class="p-4 text-sm">
            <div class="flex flex-wrap items-center justify-between gap-2">
              <h1 class="m-0 text-xl font-semibold">Posts</h1>
              <div class="flex gap-2"><ShellToolbarItems>
                  <Button @size="sm"><Icon @icon={{Plus}} />New post</Button>
                  <Button @size="sm" @variant="outline"><Icon @icon={{RefreshCw}} />Refresh</Button>
                </ShellToolbarItems></div>
            </div>
            <ul class="mt-3 grid list-none gap-2 p-0">
              {{#each POSTS as |post|}}
                <li class="rounded-md border p-3">{{post}}</li>
              {{/each}}
            </ul>
          </shell.Main>
        </AppShell>
      </SidebarProvider>
    </div>
  </template>
}
