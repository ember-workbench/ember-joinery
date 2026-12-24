import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Button, PullToRefresh } from '@ember-joinery/ember'

export default class PullToRefreshDemo extends Component {
  @tracked messages = ['Message 3', 'Message 2', 'Message 1']

  // A real app gets the new data here, and returns the promise.
  reload = (): Promise<void> =>
    new Promise(resolve =>
      setTimeout(() => {
        this.messages = [`Message ${this.messages.length + 1}`, ...this.messages]
        resolve()
      }, 600),
    )

  <template>
    {{! Joinery's own: shadcn/ui has no pull to refresh. The button does what the gesture does. }}
    <PullToRefresh
      @onRefresh={{this.reload}}
      class="h-80 w-full max-w-sm rounded-xl border bg-background text-foreground"
      as |pull|
    >
      <div class="flex items-center justify-between border-b p-3">
        <h3 class="font-semibold">Inbox</h3>
        <Button
          @variant="outline"
          @size="sm"
          disabled={{pull.isRefreshing}}
          {{on "click" pull.refresh}}
        >Refresh</Button>
      </div>
      <ul class="flex flex-col text-sm">
        {{#each this.messages as |message|}}
          <li class="border-b p-3">{{message}}</li>
        {{/each}}
      </ul>
      <p class="p-3 text-sm text-muted-foreground">On a touch screen, pull the list down.</p>
    </PullToRefresh>
  </template>
}
