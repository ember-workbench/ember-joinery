import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { waitForPromise } from '@ember/test-waiters'
import { Button, CallControls, type CallDeviceKind } from '@ember-joinery/ember'
import { srcObject } from '@ember-joinery/primitives/capture'

const stop = (stream: MediaStream | null) => stream?.getTracks().forEach(track => track.stop())

export default class CallControlsDemo extends Component {
  @tracked stream: MediaStream | null = null
  @tracked status = ''
  camera: string | undefined
  microphone: string | undefined

  open = async (): Promise<void> => {
    const stream = await waitForPromise(
      navigator.mediaDevices.getUserMedia({
        video: this.camera ? { deviceId: { exact: this.camera } } : true,
        audio: this.microphone ? { deviceId: { exact: this.microphone } } : true,
      }),
    )
    stop(this.stream)
    this.stream = stream
  }

  join = async (): Promise<void> => {
    this.status = ''
    await this.open()
  }

  useDevice = async (kind: CallDeviceKind, deviceId: string): Promise<void> => {
    if (kind === 'videoinput') this.camera = deviceId
    else this.microphone = deviceId
    await this.open()
  }

  leave = (): void => {
    stop(this.stream)
    this.stream = null
    this.status = 'You left the call.'
  }

  willDestroy(): void {
    super.willDestroy()
    stop(this.stream)
  }

  <template>
    <div class="flex w-full max-w-lg flex-col gap-3">
      {{#if this.stream}}
        <video
          class="aspect-video w-full rounded-lg bg-black object-cover"
          aria-label="Your camera"
          muted
          playsinline
          {{srcObject this.stream}}
        ></video>
        <CallControls
          @stream={{this.stream}}
          @onDeviceChange={{this.useDevice}}
          @onLeave={{this.leave}}
        />
      {{else}}
        <Button class="self-start" {{on "click" this.join}}>Join call</Button>
      {{/if}}
      <p class="text-sm" role="status">{{this.status}}</p>
    </div>
  </template>
}
