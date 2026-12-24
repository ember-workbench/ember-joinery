import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { Editor } from '@tiptap/core'
import { RemoveFormatting } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'
import { RichTextEditor, type RichTextValue } from '@ember-joinery/tiptap'

// Joinery's own: the toolbar in the template, with a button of the app between the tools.
const clearFormatting = (editor: Editor) =>
  editor.chain().focus().unsetAllMarks().clearNodes().run()

export default class RichTextEditorToolbar extends Component {
  /** Stores HTML. */
  @tracked body: RichTextValue =
    '<h3>Notes</h3><p>Ship the <strong>toolbar</strong> on <em>Friday</em>.</p>'

  setBody = (body: RichTextValue) => (this.body = body)

  <template>
    <RichTextEditor
      @name="notes"
      @label="Notes"
      @value={{this.body}}
      @onValueChange={{this.setBody}}
      class="w-full max-w-xl"
      as |e|
    >
      <e.Toolbar as |tb|>
        <tb.BlockType />
        <tb.Separator />
        <tb.Group>
          <tb.Bold />
          <tb.Italic />
          <tb.Underline />
        </tb.Group>
        <tb.Separator />
        <Button
          @variant="ghost"
          @size="icon-sm"
          aria-label="Clear formatting"
          {{on "click" (fn clearFormatting e.editor)}}
        >
          <Icon @icon={{RemoveFormatting}} />
        </Button>
        <tb.Separator />
        <tb.Group>
          <tb.Undo />
          <tb.Redo />
        </tb.Group>
      </e.Toolbar>
    </RichTextEditor>
  </template>
}
