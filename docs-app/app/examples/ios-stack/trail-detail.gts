import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ChevronRight } from 'lucide'
import { Icon, Item } from '@ember-joinery/ember'
import type { Trail, Waypoint } from './data.ts'

export interface TrailDetailSignature {
  Args: {
    trail: Trail
    /** Pushes the screen of a waypoint. It gets the click, to stop the link. */
    onOpen: (waypoint: Waypoint, event: Event) => void
  }
}

/** The second screen: the numbers of a trail, and its waypoints as rows that push a screen. */
const TrailDetail: TOC<TrailDetailSignature> = <template>
  <div class="flex flex-col gap-4 p-4">
    <p class="m-0 text-sm text-muted-foreground">{{@trail.region}} · {{@trail.grade}}</p>
    <p class="m-0 text-base">{{@trail.summary}}</p>
    <dl class="m-0 grid grid-cols-3 gap-2 text-center">
      <div class="rounded-xl border border-border p-3">
        <dt class="text-xs text-muted-foreground">Length</dt>
        <dd class="m-0 text-sm font-semibold">{{@trail.length}}</dd>
      </div>
      <div class="rounded-xl border border-border p-3">
        <dt class="text-xs text-muted-foreground">Climb</dt>
        <dd class="m-0 text-sm font-semibold">{{@trail.climb}}</dd>
      </div>
      <div class="rounded-xl border border-border p-3">
        <dt class="text-xs text-muted-foreground">Time</dt>
        <dd class="m-0 text-sm font-semibold">{{@trail.time}}</dd>
      </div>
    </dl>
  </div>
  <h2 class="m-0 px-4 pt-2 pb-1 text-sm font-semibold">Waypoints</h2>
  <ul class="m-0 list-none p-0">
    {{#each @trail.waypoints as |waypoint|}}
      <li class="border-b border-border last:border-b-0">
        <Item
          @as="a"
          href="#"
          class="min-h-11 rounded-none text-foreground no-underline"
          {{on "click" (fn @onOpen waypoint)}}
          as |item|
        >
          <item.Content>
            <item.Title>{{waypoint.name}}</item.Title>
            <item.Description>{{waypoint.distance}} from the start</item.Description>
          </item.Content>
          <item.Actions>
            <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 text-muted-foreground" />
          </item.Actions>
        </Item>
      </li>
    {{/each}}
  </ul>
</template>

export default TrailDetail
