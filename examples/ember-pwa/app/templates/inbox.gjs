import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Button, NavigationBar, NavigationBarLargeTitle, PullToRefresh } from '@ember-joinery/ember'

export default class InboxScreen extends Component {
  @tracked messages = ['Message 3', 'Message 2', 'Message 1']

  // The shell's content is the element that scrolls. The list then scrolls below the tab bar.
  scrollElement = document.querySelector('[data-jn-app-shell-main]')

  // A real app gets the new data here, and returns the promise.
  reload = () =>
    new Promise(resolve =>
      setTimeout(() => {
        this.messages = [`Message ${this.messages.length + 1}`, ...this.messages]
        resolve()
      }, 400),
    )

  <template>
    <PullToRefresh
      @name="inbox"
      @onRefresh={{this.reload}}
      @scrollElement={{this.scrollElement}}
      as |pull|
    >
      <NavigationBar @name="inbox" @largeTitle={{true}} as |bar|>
        <bar.Title>Inbox</bar.Title>
        <bar.Trailing>
          {{! The gesture needs a touch. The button is for each other input. }}
          <Button
            @name="refresh"
            @variant="ghost"
            @size="sm"
            disabled={{pull.isRefreshing}}
            {{on "click" pull.refresh}}
          >Refresh</Button>
        </bar.Trailing>
      </NavigationBar>
      <NavigationBarLargeTitle>Inbox</NavigationBarLargeTitle>
      <ul class="divide-y divide-border px-4">
        {{#each this.messages as |message|}}
          <li class="py-3 text-sm" data-test-message>{{message}}</li>
        {{/each}}
      </ul>
    </PullToRefresh>
  </template>
}
