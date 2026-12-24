import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { Editor } from '@tiptap/core'
import { RemoveFormatting } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'
import { RichTextEditor, type RichTextValue } from '@ember-joinery/tiptap'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const body = '<h3>Notes</h3><p>Ship the <strong>toolbar</strong> on <em>Friday</em>.</p>'

const clearFormatting = (editor: Editor) =>
  editor.chain().focus().unsetAllMarks().clearNodes().run()

export const story = {
  name: 'Joinery Add-ons/Tiptap/Rich Text Editor Toolbar',
  props: createStoryProps({
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    readonly: { type: 'boolean', label: 'Read only', defaultValue: false },
  }),
  actions: createStoryActions({
    onValueChange: (value: RichTextValue) =>
      `value: ${(typeof value === 'string' ? value : JSON.stringify(value)).slice(0, 80)}`,
  }),
}

// The toolbar in the template: the tools as parts, and a button of the app between them.
export const template = <template>
  <RichTextEditor
    @name="notes"
    @label="Notes"
    @defaultValue={{body}}
    @onValueChange={{story.actions.onValueChange}}
    @disabled={{story.props.disabled}}
    @readonly={{story.props.readonly}}
    style="max-width: 40rem;"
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
