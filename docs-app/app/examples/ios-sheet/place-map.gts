import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { MapPin } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'
import { PLACES, type Place } from './data.ts'

const is = (a: Place, b: Place): boolean => a === b

export interface PlaceMapSignature {
  Args: {
    selected: Place
    onSelect: (place: Place) => void
  }
  Blocks: {
    /** What is over the map at its end: the button that opens the sheet. */
    default: []
  }
}

/**
 * The screen behind the sheet: a drawing in place of a map, with a pin for each place. It is
 * higher than the screen, so it scrolls under the bar. An app puts its map here.
 */
const PlaceMap: TOC<PlaceMapSignature> = <template>
  <section
    aria-label="Map"
    class="relative box-border flex h-[56rem] flex-col justify-between bg-muted bg-[linear-gradient(var(--border)_1px,transparent_1px),linear-gradient(90deg,var(--border)_1px,transparent_1px)] bg-[size:3rem_3rem] pr-[var(--jn-safe-right)] pl-[var(--jn-safe-left)]"
  >
    <p
      role="status"
      class="sticky top-[calc(3.25rem+var(--jn-safe-top))] z-10 mx-3 mt-2 mb-0 rounded-lg border border-border bg-background px-3 py-2 text-sm"
    >
      <span class="font-medium">{{@selected.name}}</span>
      ·
      {{@selected.kind}}
      ·
      {{@selected.distance}}
    </p>
    {{#each PLACES as |place|}}
      <Button
        @variant={{if (is place @selected) "default" "outline"}}
        @size="icon"
        class="absolute size-11 rounded-full {{place.at}}"
        aria-label={{place.name}}
        aria-pressed={{if (is place @selected) "true" "false"}}
        {{on "click" (fn @onSelect place)}}
      >
        <Icon @icon={{MapPin}} />
      </Button>
    {{/each}}
    {{yield}}
  </section>
</template>

export default PlaceMap
