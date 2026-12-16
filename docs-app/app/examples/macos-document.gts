import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Save } from 'lucide'
import { Button, Icon, ShellToolbarItems, TitleBar, WindowFrame } from '@ember-joinery/ember'
import DocumentStatus from './macos-document/document-status.gts'
import Editor from './macos-document/editor.gts'
import { FILE_NAME, TEXT } from './macos-document/data.ts'

/**
 * The room for the window's own controls. `none`: a browser tab. `start`: a macOS Electron or
 * Tauri window with a hidden title bar. `overlay`: an installed desktop PWA.
 */
const controls: 'none' | 'start' | 'overlay' = 'none'

/**
 * A document window: a compact title bar, an editor that fills the window, and a status bar.
 * The window is the viewport, as in Electron.
 */
export default class MacosDocument extends Component {
  @tracked text = TEXT

  /** Whether the text has changes that are not saved. The sample starts with some. */
  @tracked edited = true

  /** The index of the caret in the text. */
  @tracked caret = 0

  @tracked encoding = 'utf-8'

  /** `Line 3, Column 12`: the lines before the caret, and the characters after the last break. */
  get position(): string {
    const before = this.text.slice(0, this.caret).split('\n')
    return `Line ${before.length}, Column ${before.at(-1)!.length + 1}`
  }

  /** Keeps the text and the caret after each key, click or change in the editor. */
  change = (event: Event) => {
    const editor = event.target as HTMLTextAreaElement
    if (editor.value !== this.text) {
      this.text = editor.value
      this.edited = true
    }
    this.caret = editor.selectionStart
  }

  /** An app writes the file here. */
  save = () => (this.edited = false)

  setEncoding = (value: string) => (this.encoding = value)

  <template>
    <WindowFrame @fill={{true}} as |frame|>
      <frame.TitleBar>
        <TitleBar
          @variant="unified-compact"
          @controls={{controls}}
          class="max-md:[--title-bar-height:2.75rem]"
          as |bar|
        >
          <bar.Title @subtitle={{if this.edited "Edited"}}>
            {{FILE_NAME}}
          </bar.Title>
          <bar.Trailing>
            {{! On the iPhone Duo outer screen, Save goes to the rail of the window. }}
            <ShellToolbarItems>
              <Button
                @variant="ghost"
                @size="icon-sm"
                aria-label="Save"
                class="max-md:size-11"
                {{on "click" this.save}}
              >
                <Icon @icon={{Save}} />
              </Button>
            </ShellToolbarItems>
          </bar.Trailing>
        </TitleBar>
      </frame.TitleBar>
      <frame.Body class="flex">
        <Editor @text={{this.text}} @onChange={{this.change}} />
      </frame.Body>
      <frame.StatusBar>
        <DocumentStatus
          @message={{if this.edited "Not saved" "Saved"}}
          @position={{this.position}}
          @encoding={{this.encoding}}
          @onEncodingChange={{this.setEncoding}}
        />
      </frame.StatusBar>
    </WindowFrame>
  </template>
}
