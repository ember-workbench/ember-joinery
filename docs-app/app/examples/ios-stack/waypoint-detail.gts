import type { TOC } from '@ember/component/template-only'
import { MapPin } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import type { Trail, Waypoint } from './data.ts'

export interface WaypointDetailSignature {
  Args: {
    trail: Trail
    waypoint: Waypoint
  }
}

/** The third screen: one waypoint of a trail. */
const WaypointDetail: TOC<WaypointDetailSignature> = <template>
  <div class="flex flex-col gap-3 p-4">
    <p class="m-0 flex items-center gap-2 text-sm text-muted-foreground">
      <Icon @icon={{MapPin}} class="size-4" />
      {{@trail.name}}
      ·
      {{@waypoint.distance}}
      from the start
    </p>
    <p class="m-0 text-base">{{@waypoint.note}}</p>
  </div>
</template>

export default WaypointDetail
