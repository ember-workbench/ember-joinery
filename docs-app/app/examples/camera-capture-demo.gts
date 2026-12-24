import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { CameraCapture } from '@ember-joinery/ember'

export default class CameraCaptureDemo extends Component {
  @tracked saved = ''

  savePhoto = (photo: Blob): void => {
    this.saved = `Saved a photo (${photo.type}).`
  }

  saveFile = (file: File): void => {
    this.saved = `Saved ${file.name}.`
  }

  <template>
    <div class="flex w-full max-w-md flex-col gap-2">
      <CameraCapture @onCapture={{this.savePhoto}} @onFile={{this.saveFile}} />
      <p class="text-sm" role="status">{{this.saved}}</p>
    </div>
  </template>
}
