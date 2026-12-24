import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { ImageEditor } from '@ember-joinery/ember'

// A picture drawn as SVG, so the example needs no file: a sky, a sun and a hill.
const PICTURE = URL.createObjectURL(
  new Blob(
    [
      `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="420">
        <rect width="640" height="420" fill="#38bdf8"/>
        <circle cx="140" cy="110" r="56" fill="#facc15"/>
        <path d="M0 300 Q 200 200 400 290 T 640 260 V 420 H 0 Z" fill="#16a34a"/>
      </svg>`,
    ],
    { type: 'image/svg+xml' },
  ),
)

export default class ImageEditorDemo extends Component {
  @tracked saved = ''

  save = (image: Blob): void => {
    this.saved = `Saved ${image.type}, ${image.size} bytes.`
  }

  <template>
    <div class="flex w-full max-w-3xl flex-col gap-2">
      <ImageEditor
        @src={{PICTURE}}
        @alt="A sun over a green hill"
        @name="photo"
        @onSave={{this.save}}
      />
      <p class="text-sm" data-test-saved>{{this.saved}}</p>
    </div>
  </template>
}
