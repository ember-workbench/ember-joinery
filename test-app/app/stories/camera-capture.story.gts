import { CameraCapture } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const log = (what: string) => (value: Blob | File) => console.log(`CameraCapture ${what}`, value)
const onCapture = log('photo')
const onFile = log('file')
const onRecord = log('video')
const facing = (value: unknown): 'user' | 'environment' =>
  value === 'environment' ? 'environment' : 'user'

export const story = {
  name: 'Joinery/Camera Capture',
  props: createStoryProps({
    facingMode: {
      type: 'select',
      label: 'Facing mode',
      defaultValue: 'user',
      options: ['user', 'environment'],
    },
    offerFile: { type: 'boolean', label: 'Offer a file', defaultValue: true },
    audio: { type: 'boolean', label: 'Record sound', defaultValue: false },
  }),
}

export const template = <template>
  <div style="width: 480px;">
    <CameraCapture
      @facingMode={{facing story.props.facingMode}}
      @onCapture={{onCapture}}
      @onRecord={{onRecord}}
      @audio={{story.props.audio}}
      @onFile={{if story.props.offerFile onFile}}
    />
  </div>
</template>
