import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, SplitView } from '@ember-joinery/ember'

interface Message {
  id: string
  from: string
  subject: string
  body: string
}

const MAILBOXES = ['Inbox', 'Drafts', 'Sent', 'Archive']

const MESSAGES: Message[] = [
  {
    id: 'launch',
    from: 'Olivia Martin',
    subject: 'Launch plan',
    body: 'The launch is on Tuesday. Tell me if the date is a problem for your team.',
  },
  {
    id: 'invoice',
    from: 'Jackson Lee',
    subject: 'Invoice 1042',
    body: 'The invoice for March is attached. Payment is due in 30 days.',
  },
  {
    id: 'lunch',
    from: 'Isabella Nguyen',
    subject: 'Lunch on Friday',
    body: 'We go to the new place on the corner at noon. Do you come with us?',
  },
]

const isSame = (a: unknown, b: unknown) => a === b

export default class SplitViewThreeColumn extends Component {
  @tracked mailbox = 'Inbox'
  @tracked message = MESSAGES[0]!

  pick = (show: (column: 'content' | 'detail') => void, mailbox: string) => {
    this.mailbox = mailbox
    show('content')
  }

  open = (show: (column: 'content' | 'detail') => void, message: Message) => {
    this.message = message
    show('detail')
  }

  <template>
    {{! Joinery's own: a mail style list and detail, as SwiftUI's three column NavigationSplitView. }}
    <SplitView @cookieName={{false}} class="h-svh" as |view|>
      <view.Sidebar @label="Mailboxes" @material={{true}} @defaultWidth={{200}}>
        <div class="flex flex-col gap-1 p-3">
          {{#each MAILBOXES as |mailbox|}}
            <Button
              @variant={{if (isSame mailbox this.mailbox) "secondary" "ghost"}}
              @size="sm"
              class="justify-start"
              {{on "click" (fn this.pick view.showColumn mailbox)}}
            >{{mailbox}}</Button>
          {{/each}}
        </div>
      </view.Sidebar>
      <view.Content @label="Messages">
        <div class="flex items-center gap-2 border-b p-2">
          <view.SidebarToggle />
          <view.BackButton />
          <h2 class="text-sm font-semibold">{{this.mailbox}}</h2>
        </div>
        <ul class="flex flex-col">
          {{#each MESSAGES as |message|}}
            <li class="border-b">
              <Button
                @variant="ghost"
                type="button"
                class="h-auto w-full flex-col items-start gap-0.5 rounded-none p-3 text-start text-sm font-normal"
                aria-current={{if (isSame message this.message) "true"}}
                {{on "click" (fn this.open view.showColumn message)}}
              >
                <span class="font-medium">{{message.from}}</span>
                <span>{{message.subject}}</span>
              </Button>
            </li>
          {{/each}}
        </ul>
      </view.Content>
      <view.Detail @label="Message">
        <div class="flex items-center gap-2 border-b p-2">
          <view.BackButton />
          <h2 class="text-sm font-semibold">{{this.message.subject}}</h2>
        </div>
        <div class="flex flex-col gap-2 p-4 text-sm">
          <p class="font-medium">{{this.message.from}}</p>
          <p>{{this.message.body}}</p>
        </div>
      </view.Detail>
    </SplitView>
  </template>
}
