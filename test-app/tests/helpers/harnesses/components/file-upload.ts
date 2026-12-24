import { triggerEvent } from '@ember/test-helpers'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'

/** A file upload, with the parts of its zone that the harness does not name. */
export class UploadParts extends FileUploadHarness {
  /** The `<label>` that fills the zone. */
  get dropzoneLabel(): HTMLLabelElement {
    return this.dropzone.querySelector('label')!
  }

  /** The icon box in the zone. */
  get dropzoneMedia(): HTMLElement {
    return this.dropzone.querySelector<HTMLElement>('[data-slot="file-upload-dropzone-media"]')!
  }

  /** The zone's title. */
  get dropzoneTitle(): HTMLElement {
    return this.dropzone.querySelector<HTMLElement>('[data-slot="file-upload-dropzone-title"]')!
  }

  /** The zone's hint. */
  get dropzoneHint(): HTMLElement {
    return this.dropzone.querySelector<HTMLElement>('[data-slot="file-upload-dropzone-hint"]')!
  }

  /** The preview image of the file with this name, or `null`. */
  imageOf(name: string): HTMLImageElement | null {
    return this.file(name).media.querySelector('img')
  }

  /** The icon of the file with this name. */
  iconOf(name: string): SVGElement {
    return this.file(name).media.querySelector('svg')!
  }

  /** Gives the input files as a script does, which a picker without `multiple` cannot. */
  async change(...files: File[]): Promise<void> {
    await triggerEvent(this.input, 'change', { files })
  }
}
