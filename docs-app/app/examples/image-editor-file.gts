import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { ImageEditor, Input, Label } from '@ember-joinery/ember'

export default class ImageEditorFile extends Component {
  @tracked file: File | undefined
  @tracked saved = ''

  choose = (event: Event): void => {
    this.file = (event.currentTarget as HTMLInputElement).files?.[0]
    this.saved = ''
  }

  save = (image: Blob): void => {
    this.saved = `Saved ${this.file?.name} as ${image.type}.`
  }

  <template>
    <div class="flex w-full max-w-3xl flex-col gap-3">
      <div class="grid w-full max-w-sm items-center gap-3">
        <Label for="photo-file">Photo</Label>
        <Input id="photo-file" type="file" accept="image/*" {{on "change" this.choose}} />
      </div>
      {{#if this.file}}
        <ImageEditor
          @src={{this.file}}
          @alt={{this.file.name}}
          @type="image/jpeg"
          @quality={{0.9}}
          @name="upload"
          @onSave={{this.save}}
        />
      {{/if}}
      <p class="text-sm" data-test-saved>{{this.saved}}</p>
    </div>
  </template>
}
