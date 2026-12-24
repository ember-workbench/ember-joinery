import type { TOC } from '@ember/component/template-only'
import { Avatar } from '@ember-joinery/ember'
import type { Message } from './data.ts'

export interface MessageViewSignature {
  Args: {
    message: Message
  }
}

/** The second screen: one message. Its actions are in the toolbar at the bottom. */
const MessageView: TOC<MessageViewSignature> = <template>
  <article class="flex flex-col gap-4 p-4">
    <h2 class="m-0 text-xl font-semibold">{{@message.subject}}</h2>
    <div class="flex items-center gap-3">
      <Avatar class="size-10" as |avatar|>
        <avatar.Fallback class="bg-primary text-primary-foreground">
          {{@message.initials}}
        </avatar.Fallback>
      </Avatar>
      <div class="min-w-0 flex-1 text-sm">
        <div class="truncate font-medium">{{@message.from}}</div>
        <div class="text-muted-foreground">To you · {{@message.time}}</div>
      </div>
    </div>
    {{#each @message.body as |paragraph|}}
      <p class="m-0 text-base leading-relaxed">{{paragraph}}</p>
    {{/each}}
  </article>
</template>

export default MessageView
