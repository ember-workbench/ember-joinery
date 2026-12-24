import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { captureMachine, photoOf, srcObject } from '@ember-joinery/primitives/capture'

export default class CaptureHeadless extends Component {
  capture = captureMachine(this, { mediaDevices: () => navigator.mediaDevices })

  @tracked size = 0

  open = (): void => this.capture.open()

  close = (): void => this.capture.closeCamera()

  snap = async (): Promise<void> => {
    const video = document.querySelector<HTMLVideoElement>('#capture-headless-video')
    if (!video) return
    const photo = await photoOf(video)
    this.size = photo.size
  }

  <template>
    <div class="flex w-full max-w-sm flex-col gap-2 text-sm">
      <p>State: <strong id="capture-headless-state">{{this.capture.state.value}}</strong></p>
      {{#if this.capture.stream}}
        <video
          id="capture-headless-video"
          class="aspect-video w-full rounded-md bg-black"
          aria-label="Camera preview"
          muted
          playsinline
          {{srcObject this.capture.stream}}
        ></video>
        <div class="flex gap-2">
          <button type="button" class="rounded-md border px-3 py-1" {{on "click" this.snap}}>Take
            photo</button>
          <button type="button" class="rounded-md border px-3 py-1" {{on "click" this.close}}>Turn
            off</button>
        </div>
      {{else}}
        <button type="button" class="rounded-md border px-3 py-1" {{on "click" this.open}}>Open the
          camera</button>
      {{/if}}
      {{#if this.size}}<p id="capture-headless-photo">The photo has {{this.size}} bytes.</p>{{/if}}
    </div>
  </template>
}
