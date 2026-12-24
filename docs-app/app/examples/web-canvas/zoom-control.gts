import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Minus, Plus } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'

/** The floating zoom control: a material over the board, at the bottom end. */
const ZoomControl: TOC<{
  Args: {
    /** The zoom, in percent. */
    zoom: number
    /** Called with the step to add: -10 or 10. */
    onZoom: (step: number) => void
  }
  Element: HTMLDivElement
}> = <template>
  <div
    role="group"
    aria-label="Zoom"
    class="jn-material flex items-center gap-1 rounded-xl border p-1 shadow-md border-border"
    data-material="popover"
    data-canvas-zoom
    ...attributes
  >
    <Button
      @name="zoom-out"
      @variant="ghost"
      @size="icon"
      class="max-md:size-11"
      aria-label="Zoom out"
      {{on "click" (fn @onZoom -10)}}
    >
      <Icon @icon={{Minus}} />
    </Button>
    <output class="min-w-12 text-center text-sm tabular-nums">{{@zoom}}%</output>
    <Button
      @name="zoom-in"
      @variant="ghost"
      @size="icon"
      class="max-md:size-11"
      aria-label="Zoom in"
      {{on "click" (fn @onZoom 10)}}
    >
      <Icon @icon={{Plus}} />
    </Button>
  </div>
</template>

export default ZoomControl
