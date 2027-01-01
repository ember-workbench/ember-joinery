import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import FileDropzone from 'ember-file-upload/components/file-dropzone'
import type { UploadFile } from 'ember-file-upload'
import { Upload as UploadIcon } from 'lucide'
import Icon from '@ember-joinery/ember/components/icon'
import type { FileUploadContext } from './context.ts'

/** The value of an attribute that is there, with no value, while `on` is true. */
const flag = (on: boolean | undefined): '' | undefined => (on ? '' : undefined)

/** What a drop zone's block gets: whether files are dragged over it, and whether it can tell. */
export interface FileUploadDropzoneState {
  /** Whether files are dragged over the zone now. */
  isDragging: boolean
  /** Whether the browser can drag and drop files (every evergreen browser can). */
  isSupported: boolean
}

export interface FileUploadDropzoneSignature {
  Args: {
    /** The `<FileUpload>` it belongs to; `u.Dropzone` comes with it. */
    upload: FileUploadContext
  }
  Blocks: {
    /**
     * What the zone shows, in place of its icon, prompt and hint. It names the zone's file
     * input, so say what a press on it does.
     */
    default: [zone: FileUploadDropzoneState]
  }
  /** ember-file-upload's `FileDropzone`: a `<div>`. */
  Element: HTMLElement
}

interface DropzoneStatusSignature {
  Args: { rejected: string | undefined; leftOut: string | undefined }
  Element: HTMLDivElement
}

/** Names the files that the last choice or drop turned away or left out. */
const DropzoneStatus: TOC<DropzoneStatusSignature> = <template>
  {{! A live region already in the page, so what is put in it is announced. }}
  <div
    class="jn-file-upload-status"
    data-slot="file-upload-status"
    role="status"
    data-test-jn-part="status"
  >
    {{#if @rejected}}
      <p data-slot="file-upload-rejected" data-test-jn-part="rejected">{{@rejected}}</p>
    {{/if}}
    {{#if @leftOut}}
      <p data-slot="file-upload-left-out" data-test-jn-part="left-out">{{@leftOut}}</p>
    {{/if}}
  </div>
</template>

/**
 * The zone to drop files on, or to press to choose them: ember-file-upload's `FileDropzone`
 * around a visually hidden `<input type="file">`, in the look of shadcn's Empty with a dashed
 * border. It turns `--primary` while files are dragged over it, shows the focus ring while its
 * input has focus, and names the files a choice or drop turned away under its prompt, in a
 * status region that is always there (empty until then), so screen readers announce it.
 */
export default class FileUploadDropzone extends Component<FileUploadDropzoneSignature> {
  @tracked isDragging = false

  get state() {
    return this.args.upload.state
  }

  get labels() {
    return this.args.upload.labels
  }

  get rejected(): string | undefined {
    const names = this.state.rejected
    return names.length ? this.labels.rejectedLabel([...names]) : undefined
  }

  get leftOut(): string | undefined {
    const names = this.state.leftOut
    return names.length ? this.labels.leftOutLabel([...names]) : undefined
  }

  get title(): string {
    return this.isDragging ? this.labels.dropLabel : this.labels.prompt
  }

  /** Whether to say files can be dropped: only where they can be, and while it takes them. */
  showsHint = (isSupported: boolean): boolean =>
    isSupported && !this.state.disabled && !this.isDragging

  get description(): string | undefined {
    return this.labels.description ?? this.state.accept
  }

  enter = (): void => {
    if (!this.state.disabled) this.isDragging = true
  }

  leave = (): void => {
    this.isDragging = false
  }

  drop = (files: UploadFile[], transfer: { files: File[] }): void => {
    this.isDragging = false
    this.state.onDrop(files, transfer)
  }

  <template>
    <FileDropzone
      @queue={{this.state.queue}}
      @multiple={{this.state.multiple}}
      @filter={{this.state.filter}}
      @onDragEnter={{this.enter}}
      @onDragLeave={{this.leave}}
      @onDrop={{this.drop}}
      class="jn-file-upload-dropzone"
      data-slot="file-upload-dropzone"
      data-dragging={{flag this.isDragging}}
      data-disabled={{flag this.state.disabled}}
      data-invalid={{flag @upload.invalid}}
      data-test-jn-part="dropzone"
      ...attributes
      as |dropzone|
    >
      <label class="jn-file-upload-dropzone-label" data-slot="file-upload-dropzone-label">
        {{! eslint-disable-next-line ember/template-require-input-label -- The label of the field replaces the text of the drop zone. }}
        <input
          id={{@upload.inputId}}
          class="jn-file-upload-input"
          type="file"
          accept={{this.state.accept}}
          multiple={{this.state.multiple}}
          disabled={{this.state.disabled}}
          required={{@upload.required}}
          aria-label={{@upload.label}}
          aria-invalid={{if @upload.invalid "true"}}
          aria-describedby={{@upload.describedBy}}
          data-test-jn-part="input"
          {{this.state.queue.selectFile
            filter=this.state.filter
            onFilesSelected=this.state.onSelect
          }}
        />
        {{#if (has-block)}}
          {{yield (hash isDragging=this.isDragging isSupported=dropzone.supported)}}
        {{else}}
          <span class="jn-empty-header" data-slot="file-upload-dropzone-header">
            <span class="jn-empty-media jn-empty-media-icon" data-slot="file-upload-dropzone-media">
              <Icon @icon={{UploadIcon}} />
            </span>
            <span class="jn-empty-title jn-font-heading" data-slot="file-upload-dropzone-title">
              {{this.title}}
            </span>
            {{#if (this.showsHint dropzone.supported)}}
              <span class="jn-empty-description" data-slot="file-upload-dropzone-hint">
                {{this.labels.hint}}
              </span>
            {{/if}}
            {{#if this.description}}
              <span class="jn-empty-description" data-slot="file-upload-dropzone-description">
                {{this.description}}
              </span>
            {{/if}}
          </span>
        {{/if}}
      </label>
      <DropzoneStatus @rejected={{this.rejected}} @leftOut={{this.leftOut}} />
    </FileDropzone>
  </template>
}
