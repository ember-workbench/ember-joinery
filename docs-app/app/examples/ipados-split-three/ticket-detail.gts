import type { TOC } from '@ember/component/template-only'
import { MessagesSquare } from 'lucide'
import { Avatar, Empty, Icon } from '@ember-joinery/ember'
import { AGENT, type Ticket } from './data.ts'

const isAgent = (from: string) => from === AGENT

/** The detail's content: the messages of a conversation, or an empty state. */
const TicketDetail: TOC<{ Args: { ticket: Ticket | undefined } }> = <template>
  {{#if @ticket}}
    <div class="flex flex-col gap-4 p-4 pb-[calc(var(--jn-safe-bottom)+1rem)]">
      <div class="flex items-center gap-3">
        <Avatar class="size-10" as |avatar|>
          <avatar.Fallback class="bg-primary text-primary-foreground">
            {{@ticket.initials}}
          </avatar.Fallback>
        </Avatar>
        <div class="min-w-0 flex-1">
          <p class="m-0 truncate text-sm font-medium">{{@ticket.customer}}</p>
          <p class="m-0 text-xs text-muted-foreground">{{@ticket.id}} · {{@ticket.time}}</p>
        </div>
      </div>
      <ol class="m-0 flex list-none flex-col gap-3 p-0">
        {{#each @ticket.messages as |message|}}
          <li
            class="max-w-[85%] rounded-2xl border px-4 py-3 text-sm
              {{if (isAgent message.from) 'self-end bg-muted' 'self-start'}}
              border-border"
            data-message
          >
            <p class="m-0 text-xs font-medium">{{message.from}} · {{message.time}}</p>
            <p class="m-0 mt-1">{{message.body}}</p>
          </li>
        {{/each}}
      </ol>
    </div>
  {{else}}
    <Empty class="m-4 min-h-80 border border-dashed" as |e|>
      <e.Header>
        <e.Media @variant="icon">
          <Icon @icon={{MessagesSquare}} />
        </e.Media>
        <e.Title>No conversation</e.Title>
        <e.Description>Select a conversation from the list.</e.Description>
      </e.Header>
    </Empty>
  {{/if}}
</template>

export default TicketDetail
