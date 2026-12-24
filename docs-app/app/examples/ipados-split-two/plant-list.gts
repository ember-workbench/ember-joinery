import type { TOC } from '@ember/component/template-only'
import { Leaf, Star } from 'lucide'
import { Empty, Icon } from '@ember-joinery/ember'
import { watering, type Plant } from './data.ts'

/** The detail's content: the plants of a collection, or an empty state. */
const PlantList: TOC<{ Args: { plants: Plant[] } }> = <template>
  {{#if @plants.length}}
    <ul class="m-0 list-none divide-y px-4 pb-[calc(var(--jn-safe-bottom)+1rem)] divide-border">
      {{#each @plants as |plant|}}
        <li class="flex min-h-14 items-center gap-3 py-2" data-plant={{plant.name}}>
          <span
            aria-hidden="true"
            class="flex size-9 shrink-0 items-center justify-center rounded-full bg-muted"
          >
            <Icon @icon={{Leaf}} class="size-4" />
          </span>
          <span class="min-w-0 flex-1">
            <span class="flex items-center gap-1.5 text-sm font-medium">
              <span class="truncate">{{plant.name}}</span>
              {{#if plant.favourite}}
                <Icon @icon={{Star}} class="size-3.5 shrink-0" />
                <span class="sr-only">Favourite</span>
              {{/if}}
            </span>
            <span class="block truncate text-xs text-muted-foreground">
              {{plant.species}}
              ·
              {{plant.room}}
            </span>
          </span>
          <span class="shrink-0 text-xs text-muted-foreground">{{watering plant}}</span>
        </li>
      {{/each}}
    </ul>
  {{else}}
    <Empty class="mx-4 min-h-80 border border-dashed" as |e|>
      <e.Header>
        <e.Media @variant="icon">
          <Icon @icon={{Leaf}} />
        </e.Media>
        <e.Title>No plants</e.Title>
        <e.Description>This collection has no plants.</e.Description>
      </e.Header>
    </Empty>
  {{/if}}
</template>

export default PlantList
