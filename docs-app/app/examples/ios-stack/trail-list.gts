import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ChevronRight } from 'lucide'
import { Icon, Item } from '@ember-joinery/ember'
import { TRAILS, type Trail } from './data.ts'

export interface TrailListSignature {
  Args: {
    /** Pushes the screen of a trail. It gets the click, to stop the link. */
    onOpen: (trail: Trail, event: Event) => void
  }
}

/** The first screen: each trail is a row that pushes its screen. */
const TrailList: TOC<TrailListSignature> = <template>
  <ul class="m-0 list-none p-0">
    {{#each TRAILS as |trail|}}
      <li class="border-b border-border last:border-b-0">
        <Item
          @as="a"
          href="#"
          class="min-h-11 rounded-none text-foreground no-underline"
          {{on "click" (fn @onOpen trail)}}
          as |item|
        >
          <item.Content>
            <item.Title>{{trail.name}}</item.Title>
            <item.Description>{{trail.region}} · {{trail.length}}</item.Description>
          </item.Content>
          <item.Actions>
            <span class="text-sm text-muted-foreground">{{trail.grade}}</span>
            <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 text-muted-foreground" />
          </item.Actions>
        </Item>
      </li>
    {{/each}}
  </ul>
</template>

export default TrailList
