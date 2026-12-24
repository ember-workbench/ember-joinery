import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon } from '@ember-joinery/ember'
import { GROUPS, plantsIn, type Collection } from './data.ts'

const current = (collection: Collection, shown: Collection) =>
  collection === shown ? 'page' : undefined
const count = (collection: Collection) => plantsIn(collection).length

export interface CollectionListSignature {
  Args: {
    /** The collection that the detail shows. */
    current: Collection
    /** Shows a collection. It gets the click, to stop the link. */
    onPick: (collection: Collection, event: Event) => void
  }
}

/** The sidebar's navigation: each group of collections, with the number of plants in each. */
const CollectionList: TOC<CollectionListSignature> = <template>
  <div
    class="flex flex-col gap-4 pe-2 pb-[calc(var(--jn-safe-bottom)+1rem)] ps-[calc(var(--jn-safe-left)+0.5rem)]"
  >
    {{#each GROUPS as |group|}}
      <div>
        <h3 class="m-0 px-3 pb-1 text-xs font-medium">{{group.label}}</h3>
        <ul class="m-0 flex list-none flex-col gap-0.5 p-0">
          {{#each group.collections as |collection|}}
            <li>
              <a
                href="#"
                aria-current={{current collection @current}}
                data-collection={{collection.name}}
                class="flex min-h-11 items-center gap-3 rounded-lg px-3 text-sm text-sidebar-foreground no-underline outline-none hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus-visible:ring-2 focus-visible:ring-sidebar-ring aria-[current=page]:bg-sidebar-accent aria-[current=page]:font-medium aria-[current=page]:text-sidebar-accent-foreground"
                {{on "click" (fn @onPick collection)}}
              >
                <Icon @icon={{collection.icon}} class="size-4 shrink-0" />
                <span class="min-w-0 flex-1 truncate">{{collection.name}}</span>
                <span class="text-xs tabular-nums">{{count collection}}</span>
              </a>
            </li>
          {{/each}}
        </ul>
      </div>
    {{/each}}
  </div>
</template>

export default CollectionList
