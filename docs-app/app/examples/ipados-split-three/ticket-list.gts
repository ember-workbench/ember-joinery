import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { Ticket } from './data.ts'

const current = (ticket: Ticket, shown: Ticket | undefined) =>
  ticket === shown ? 'true' : undefined
const preview = (ticket: Ticket) => ticket.messages.at(-1)?.body

export interface TicketListSignature {
  Args: {
    tickets: Ticket[]
    /** The ticket that the detail shows. */
    current: Ticket | undefined
    /** Shows a ticket. It gets the click, to stop the link. */
    onOpen: (ticket: Ticket, event: Event) => void
  }
}

/**
 * The content column's list: the conversations of a queue. The row of the open conversation
 * has a tint, and its small text then has the main colour, because muted text on a tint is too
 * light.
 */
const TicketList: TOC<TicketListSignature> = <template>
  {{#if @tickets.length}}
    <ul class="m-0 list-none p-0 pb-(--jn-safe-bottom)">
      {{#each @tickets as |ticket|}}
        <li class="border-b border-border">
          <a
            href="#"
            aria-current={{current ticket @current}}
            data-ticket={{ticket.id}}
            class="group flex min-h-11 flex-col gap-0.5 px-4 py-3 text-sm text-foreground no-underline outline-none hover:bg-accent focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset aria-[current=true]:bg-accent"
            {{on "click" (fn @onOpen ticket)}}
          >
            <span class="flex items-baseline justify-between gap-2">
              <span class="truncate font-medium">{{ticket.customer}}</span>
              <span
                class="shrink-0 text-xs text-muted-foreground group-hover:text-accent-foreground group-aria-[current=true]:text-accent-foreground"
              >{{ticket.time}}</span>
            </span>
            <span class="truncate" data-ticket-subject>{{ticket.subject}}</span>
            <span
              class="line-clamp-2 text-xs text-muted-foreground group-hover:text-accent-foreground group-aria-[current=true]:text-accent-foreground"
            >{{preview ticket}}</span>
          </a>
        </li>
      {{/each}}
    </ul>
  {{else}}
    <p class="m-0 p-4 text-sm text-muted-foreground">This queue has no conversations.</p>
  {{/if}}
</template>

export default TicketList
