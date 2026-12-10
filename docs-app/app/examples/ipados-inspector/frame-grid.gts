import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { Toggle } from '@ember-joinery/ember'
import type { Frame } from './data.ts'

const pressed = (item: Frame, selected: Frame) => item === selected

export interface FrameGridSignature {
  Args: {
    frames: Frame[]
    /** The frame that the inspector shows. */
    selected: Frame
    onSelect: (item: Frame) => void
  }
}

/** The document: a grid of frames. Each frame is a button that selects it. */
const FrameGrid: TOC<FrameGridSignature> = <template>
  <ul
    class="m-0 grid list-none grid-cols-[repeat(auto-fill,minmax(10rem,1fr))] gap-4 p-4 pb-[calc(var(--jn-safe-bottom)+1rem)] ps-[calc(var(--jn-safe-left)+1rem)]"
  >
    {{#each @frames as |item|}}
      <li>
        <Toggle
          @pressed={{pressed item @selected}}
          @onPressedChange={{fn @onSelect item}}
          data-frame={{item.number}}
          class="flex h-auto w-full cursor-pointer flex-col items-stretch gap-1.5 rounded-xl border bg-card p-2 text-start text-card-foreground outline-none focus-visible:ring-2 focus-visible:ring-ring aria-pressed:border-primary aria-pressed:bg-card aria-pressed:ring-2 aria-pressed:ring-primary box-border"
        >
          <span
            aria-hidden="true"
            class="flex aspect-video items-center justify-center rounded-lg bg-muted text-2xl font-semibold"
          >{{item.number}}</span>
          <span class="truncate text-sm font-medium" data-frame-title>{{item.title}}</span>
          <span class="text-xs text-muted-foreground" data-frame-shot>
            {{item.shot}}
            ·
            {{item.seconds}}
            s
          </span>
        </Toggle>
      </li>
    {{/each}}
  </ul>
</template>

export default FrameGrid
