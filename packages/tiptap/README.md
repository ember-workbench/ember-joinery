# @ember-joinery/tiptap

A rich-text editor in shadcn/ui's look for Ember, an opt-in add-on to
[Joinery](https://ember-workbench.dev/joinery/): a document with a formatting toolbar (a text
style menu, toggles for the marks and blocks, undo and redo, each with a tooltip), stored as
HTML or JSON, on [Tiptap](https://tiptap.dev) 3 and its StarterKit.

```bash
npm install @ember-joinery/tiptap @ember-joinery/ember @tiptap/core @tiptap/pm @switchyard-ts/core @switchyard-ts/ember @real-enums/core
```

`@tiptap/starter-kit` comes with it; Tiptap's core and ProseMirror are its peers, so an app and
the extensions it adds share one copy (keep them on StarterKit's version). Nothing in Joinery's
core packages imports this one, so an app that doesn't install it doesn't load Tiptap. It ships
no CSS of its own: `@ember-joinery/ember`'s `joinery.css` (or any of its styles) styles its
parts, as it does every Joinery component. shadcn/ui has no rich-text editor, so it is drawn
from the nearest shadcn parts: an Input Group holding the toolbar (a block-start addon) and the
document, with a Dropdown Menu, toggles, Buttons, Tooltips and Separators in the toolbar.

```gts
import { RichTextEditor } from '@ember-joinery/tiptap'

<template>
  {{! stores HTML; '' when empty }}
  <RichTextEditor
    @value={{this.body}}
    @onValueChange={{this.setBody}}
    @placeholder="Write something"
  />

  {{! the toolbar in the template, with a button of the app; stores Tiptap's JSON }}
  <RichTextEditor @output="json" @onValueChange={{this.setComment}} as |e|>
    <e.Toolbar as |tb|>
      <tb.Group><tb.Bold /><tb.Italic /></tb.Group>
      <tb.Separator />
      <InsertMention @editor={{e.editor}} />
    </e.Toolbar>
  </RichTextEditor>
</template>
```

The value is controlled or not (`@value`, `@defaultValue`, `@onValueChange`); a new `@value`
from outside replaces the document without a change. In the block, `e.Toolbar` gives the tools
as parts, in template order: `tb.BlockType`, `tb.Bold`, `tb.Italic`, `tb.Underline`, `tb.Strike`,
`tb.Code`, `tb.BulletList`, `tb.OrderedList`, `tb.Blockquote`, `tb.CodeBlock`, `tb.Undo`,
`tb.Redo`, with `tb.Group` and `tb.Separator`. A button of the app in the toolbar joins its arrow
keys. Without a block, `@toolbar` picks the tools of the default toolbar (`block-type`, `bold`,
…, `redo`), or `false` hides it. `@headingLevels` picks the headings that the text style menu
offers. `@starterKit`, `@extensions` and `@onCreate` reach Tiptap itself.
The document is a `textbox` that a `<label for>` with its `@id` names; the toolbar is WAI-ARIA's
toolbar (one tab stop, the arrow keys between its controls, flipped right to left), and every
string is an argument (`@labels`). `toPlainText(value)` reads HTML and JSON alike.

Its harness, `RichTextEditorHarness`, is in `@ember-joinery/tiptap/test-support`:

```ts
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'

const body = new RichTextEditorHarness('body')
await body.typeText('Shipping today')
await body.selectAll()
await body.press('bold')
await body.read('isActive', 'bold').should.be.true()
await body.read('html').should.equal('<p><strong>Shipping today</strong></p>')
await body.setBlockType('Heading 2')
```

The HTML is whatever Tiptap's schema allows, but it is still user input: sanitize it on the
server before rendering it anywhere else.

Full documentation: the Rich Text Editor page of the guide at
**https://ember-workbench.dev/joinery/guide/**. Built on [Tiptap](https://github.com/ueberdosis/tiptap)
(MIT); design from [shadcn/ui](https://ui.shadcn.com/) (MIT).
