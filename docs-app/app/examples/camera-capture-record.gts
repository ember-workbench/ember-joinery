import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { CameraCapture } from '@ember-joinery/ember'

export default class CameraCaptureRecord extends Component {
  @tracked saved = ''

  saveVideo = (video: Blob): void => {
    this.saved = `Saved a video (${video.type.split(';')[0]}).`
  }

  <template>
    <div class="flex w-full max-w-md flex-col gap-2">
      <CameraCapture @audio={{true}} @onRecord={{this.saveVideo}} />
      <p class="text-sm" role="status">{{this.saved}}</p>
    </div>
  </template>
}
