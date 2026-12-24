import type { TOC } from '@ember/component/template-only'
import { MailOpen } from 'lucide'
import { Empty, Icon } from '@ember-joinery/ember'
import type { Message } from './data.ts'

interface MessageViewSignature {
  Args: {
    message: Message | undefined
  }
  Element: HTMLElement
}

/**
 * The detail: the selected message. It scrolls and holds no control, so it has a tab stop for
 * the keyboard.
 */
const MessageView: TOC<MessageViewSignature> = <template>
  <article
    tabindex="0"
    class="overflow-y-auto p-6 outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"
    ...attributes
  >
    {{#if @message}}
      <header class="border-b pb-4 border-border">
        <h2 class="m-0 text-lg font-semibold">{{@message.subject}}</h2>
        <p class="m-0 pt-2 text-sm font-medium">{{@message.from}}</p>
        <p class="m-0 text-xs text-muted-foreground">{{@message.address}}
          &middot;
          {{@message.date}}</p>
      </header>
      <div class="flex max-w-prose flex-col gap-4 pt-4 text-sm leading-6">
        {{#each @message.body as |paragraph|}}
          <p class="m-0">{{paragraph}}</p>
        {{/each}}
      </div>
    {{else}}
      <Empty as |e|>
        <e.Header>
          <e.Media @variant="icon">
            <Icon @icon={{MailOpen}} />
          </e.Media>
          <e.Title>No message selected</e.Title>
          <e.Description>Select a message in the list to read it.</e.Description>
        </e.Header>
      </Empty>
    {{/if}}
  </article>
</template>

export default MessageView
