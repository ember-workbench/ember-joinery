import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Button, CallControls, type CallDeviceKind } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Call Controls',
  props: createStoryProps({
    canLeave: { type: 'boolean', label: 'Offer Leave', defaultValue: true },
  }),
}

class Call extends Component<{ Args: { canLeave: boolean } }> {
  @tracked stream: MediaStream | null = null

  join = async (): Promise<void> => {
    this.stream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true })
  }

  useDevice = (kind: CallDeviceKind, deviceId: string): void => {
    console.log('CallControls device', kind, deviceId)
  }

  leave = (): void => {
    this.stream?.getTracks().forEach(track => track.stop())
    this.stream = null
  }

  willDestroy(): void {
    super.willDestroy()
    this.leave()
  }

  <template>
    {{#if this.stream}}
      <CallControls
        @stream={{this.stream}}
        @onDeviceChange={{this.useDevice}}
        @onLeave={{if @canLeave this.leave}}
      />
    {{else}}
      <Button {{on "click" this.join}}>Join call</Button>
    {{/if}}
  </template>
}

export const template = <template><Call @canLeave={{story.props.canLeave}} /></template>
