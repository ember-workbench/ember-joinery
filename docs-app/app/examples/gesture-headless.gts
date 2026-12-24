import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import {
  DEFAULT_CAMERA_2D,
  elementRef,
  gesture,
  gestureMachine,
  pan2D,
  transform2D,
  zoom2D,
  type Camera2D,
} from '@ember-joinery/primitives/gesture'

/** A headless view: the machine turns pointer and wheel events into pans and zooms. */
export default class GestureHeadless extends Component {
  @tracked camera: Camera2D = DEFAULT_CAMERA_2D
  @tracked gestures = 0

  machine = gestureMachine(this, {
    drag: (dx, dy) => (this.camera = pan2D(this.camera, dx, dy)),
    zoom: (factor, clientX, clientY) => {
      const box = this.box?.getBoundingClientRect()
      if (!box) return
      this.camera = zoom2D(this.camera, factor, clientX - box.left, clientY - box.top)
    },
    end: () => this.gestures++,
  })

  box: HTMLElement | null = null
  register = (element: HTMLElement | null) => (this.box = element)

  <template>
    <div
      data-test-jn="gesture-view"
      class="relative h-48 w-full max-w-sm cursor-grab overflow-hidden rounded-md border bg-muted"
      {{gesture this.machine}}
      {{elementRef this.register}}
    >
      <div class="absolute top-0 left-0 origin-top-left" {{transform2D this.camera}}>
        <div
          class="flex size-40 items-center justify-center rounded-md bg-primary text-primary-foreground"
        >
          Drag me
        </div>
      </div>
    </div>
    <p class="mt-2 text-sm text-muted-foreground">
      <output data-test-jn-part="count">Gestures: {{this.gestures}}</output>
    </p>
  </template>
}
