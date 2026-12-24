import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { Item } from '@ember-joinery/ember'
import type { Message } from './data.ts'

const first = (body: string[]): string => body[0] ?? ''

export interface InboxListSignature {
  Args: {
    messages: Message[]
    /** Pushes the screen of a message. It gets the click, to stop the link. */
    onOpen: (message: Message, event: Event) => void
  }
}

/** The first screen: each message is a row that pushes its screen. */
const InboxList: TOC<InboxListSignature> = <template>
  {{#if @messages.length}}
    <ul class="m-0 list-none p-0">
      {{#each @messages key="id" as |message|}}
        <li class="border-b border-border last:border-b-0">
          <Item
            @as="a"
            href="#"
            class="min-h-11 items-start rounded-none text-foreground no-underline"
            {{on "click" (fn @onOpen message)}}
            as |item|
          >
            <item.Media class="mt-1.5 w-2">
              {{#if message.unread}}
                <span class="size-2 rounded-full bg-primary"></span>
                <span class="sr-only">Unread</span>
              {{/if}}
            </item.Media>
            <item.Content>
              <item.Title class={{if message.unread "font-semibold"}}>{{message.from}}</item.Title>
              <item.Description class="text-foreground">{{message.subject}}</item.Description>
              <item.Description class="line-clamp-2">{{first message.body}}</item.Description>
            </item.Content>
            <item.Actions class="mt-0.5 self-start text-xs text-muted-foreground">
              {{message.time}}
            </item.Actions>
          </Item>
        </li>
      {{/each}}
    </ul>
  {{else}}
    <p class="m-0 px-4 py-8 text-center text-sm text-muted-foreground">No messages.</p>
  {{/if}}
</template>

export default InboxList
