import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon } from '@ember-joinery/ember'
import { PRODUCT, QUEUES, ticketsIn, type Queue } from './data.ts'

const current = (queue: Queue, shown: Queue) => (queue === shown ? 'page' : undefined)
const count = (queue: Queue) => ticketsIn(queue).length

export interface QueueListSignature {
  Args: {
    /** The queue that the content column shows. */
    current: Queue
    /** Shows a queue. It gets the click, to stop the link. */
    onPick: (queue: Queue, event: Event) => void
  }
}

/**
 * The sidebar's navigation: the queues, with the number of conversations in each. The column
 * is the material, so this has no bar and no fill of its own. Its text has the main colour:
 * muted text on glass can be too light.
 */
const QueueList: TOC<QueueListSignature> = <template>
  <div
    class="flex flex-col gap-1 pe-2 pt-(--jn-safe-top) pb-[calc(var(--jn-safe-bottom)+1rem)] ps-[calc(var(--jn-safe-left)+0.5rem)] text-sidebar-foreground"
  >
    <h2 class="m-0 flex h-11 items-center px-3 text-base font-semibold">{{PRODUCT}}</h2>
    <ul class="m-0 flex list-none flex-col gap-0.5 p-0">
      {{#each QUEUES as |queue|}}
        <li>
          <a
            href="#"
            aria-current={{current queue @current}}
            data-queue={{queue.name}}
            class="flex min-h-11 items-center gap-3 rounded-lg px-3 text-sm text-sidebar-foreground no-underline outline-none hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus-visible:ring-2 focus-visible:ring-sidebar-ring aria-[current=page]:bg-sidebar-accent aria-[current=page]:font-medium aria-[current=page]:text-sidebar-accent-foreground"
            {{on "click" (fn @onPick queue)}}
          >
            <Icon @icon={{queue.icon}} class="size-4 shrink-0" />
            <span class="min-w-0 flex-1 truncate">{{queue.name}}</span>
            <span class="text-xs tabular-nums">{{count queue}}</span>
          </a>
        </li>
      {{/each}}
    </ul>
  </div>
</template>

export default QueueList
