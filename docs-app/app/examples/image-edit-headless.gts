import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import {
  canUndo,
  createImageEdit,
  pushHistory,
  rotateImage,
  setCrop,
  setCropRatio,
  startHistory,
  undoHistory,
  type ImageEdit,
} from '@ember-joinery/primitives/image-edit'

/** The edits as plain data: each button makes a new edit, and the history keeps the old ones. */
export default class ImageEditHeadless extends Component {
  @tracked history = startHistory(createImageEdit(640, 480))

  get edit(): ImageEdit {
    return this.history.present
  }

  get canUndo(): boolean {
    return canUndo(this.history)
  }

  #push(next: ImageEdit): void {
    this.history = pushHistory(this.history, next)
  }

  square = (): void => this.#push(setCropRatio(this.edit, '1:1'))
  small = (): void => this.#push(setCrop(this.edit, { width: 200 }))
  rotate = (): void => this.#push(rotateImage(this.edit, 'right'))
  undo = (): void => {
    this.history = undoHistory(this.history)
  }

  <template>
    <div data-test-jn="image-edit-demo" class="flex flex-col gap-3">
      <div class="flex flex-wrap gap-2">
        <button
          type="button"
          class="rounded-md border px-3 py-1 text-sm"
          {{on "click" this.square}}
        >Square</button>
        <button
          type="button"
          class="rounded-md border px-3 py-1 text-sm"
          {{on "click" this.small}}
        >Width 200</button>
        <button
          type="button"
          class="rounded-md border px-3 py-1 text-sm"
          {{on "click" this.rotate}}
        >Rotate right</button>
        <button
          type="button"
          class="rounded-md border px-3 py-1 text-sm"
          disabled={{if this.canUndo false true}}
          {{on "click" this.undo}}
        >Undo</button>
      </div>
      <output data-test-jn-part="state" class="font-mono text-sm">
        Rotation
        {{this.edit.rotation}}°, crop
        {{this.edit.crop.width}}
        ×
        {{this.edit.crop.height}}
        at
        {{this.edit.crop.x}},
        {{this.edit.crop.y}}
      </output>
    </div>
  </template>
}
