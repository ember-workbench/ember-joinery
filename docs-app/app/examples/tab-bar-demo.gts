import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { House, Inbox, Settings } from 'lucide'
import { Icon, TabBar } from '@ember-joinery/ember'

const TABS = [
  { label: 'Home', icon: House },
  { label: 'Inbox', icon: Inbox },
  { label: 'Settings', icon: Settings },
]

export default class TabBarDemo extends Component {
  @tracked current = 'Home'

  isCurrent = (label: string) => this.current === label

  // An app with a router uses `<LinkTo {{bar.item}}>`; the guide has one page, so it stays here.
  go = (label: string, event: Event) => {
    event.preventDefault()
    this.current = label
  }

  <template>
    {{! Joinery's own: shadcn/ui has no tab bar. The frame stands for a phone's screen. }}
    <div
      class="h-80 w-full max-w-sm overflow-y-auto rounded-xl border bg-background text-foreground"
    >
      <div class="min-h-full p-4">
        <h3 class="text-lg font-semibold">{{this.current}}</h3>
        <p class="text-sm text-muted-foreground">The content of this section.</p>
      </div>
      <TabBar as |bar|>
        {{#each TABS as |tab|}}
          <bar.Item
            @href="#{{tab.label}}"
            @current={{this.isCurrent tab.label}}
            {{on "click" (fn this.go tab.label)}}
          >
            <Icon @icon={{tab.icon}} /><span>{{tab.label}}</span>
          </bar.Item>
        {{/each}}
      </TabBar>
    </div>
  </template>
}
