import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon } from '@ember-joinery/ember'
import { MAILBOXES } from './data.ts'

const is = (a: string, b: string) => a === b

interface MailboxListSignature {
  Args: {
    /** The id of the current mailbox. */
    current: string
    /** Called with the id of a mailbox and the click on its link. */
    onNavigate: (id: string, event: Event) => void
  }
}

/** The sidebar: one link for each mailbox. A link is 44px high on a phone. */
const MailboxList: TOC<MailboxListSignature> = <template>
  <ul class="m-0 flex list-none flex-col gap-0.5 p-2">
    {{#each MAILBOXES key="id" as |mailbox|}}
      <li>
        <a
          href="#"
          aria-current={{if (is mailbox.id @current) "page"}}
          class="flex min-h-8 items-center gap-2 rounded-md px-2 text-sm text-sidebar-foreground no-underline hover:bg-sidebar-accent hover:text-sidebar-accent-foreground aria-[current=page]:bg-sidebar-accent aria-[current=page]:font-medium aria-[current=page]:text-sidebar-accent-foreground max-md:min-h-11"
          {{on "click" (fn @onNavigate mailbox.id)}}
        >
          <Icon @icon={{mailbox.icon}} class="size-4 shrink-0" />
          <span class="truncate">{{mailbox.title}}</span>
        </a>
      </li>
    {{/each}}
  </ul>
</template>

export default MailboxList
