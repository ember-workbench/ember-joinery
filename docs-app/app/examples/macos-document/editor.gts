import type { TOC } from '@ember/component/template-only'
import { on } from '@ember/modifier'
import { Textarea } from '@ember-joinery/ember'

interface EditorSignature {
  Args: {
    /** The text of the document. */
    text: string
    /** Called with each event that can change the text or move the caret. */
    onChange: (event: Event) => void
  }
}

/** The editor: one text area that fills the body of the window, and scrolls by itself. */
const Editor: TOC<EditorSignature> = <template>
  <main class="flex min-h-0 min-w-0 flex-1">
    <Textarea
      @value={{@text}}
      aria-label="Text of the document"
      spellcheck="false"
      class="h-full min-h-0 w-full flex-1 resize-none rounded-none border-0 bg-transparent p-6 font-mono text-sm leading-6 shadow-none focus-visible:ring-inset"
      {{on "input" @onChange}}
      {{on "keyup" @onChange}}
      {{on "click" @onChange}}
    />
  </main>
</template>

export default Editor
