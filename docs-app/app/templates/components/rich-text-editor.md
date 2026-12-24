# Rich Text Editor

A rich-text editor with a formatting toolbar, and with undo and redo. The toolbar has headings,
bold, italic, underline, strikethrough, code, lists, quotes and code blocks. The editor stores
HTML or JSON.

<div class="callout">

**An opt-in add-on.** Rich Text Editor is its own package, `@ember-joinery/tiptap`, built on
[Tiptap](https://tiptap.dev) 3 and its StarterKit. Nothing in Joinery's core packages imports
it. An app that does not install it does not load Tiptap or ProseMirror.

</div>

shadcn/ui has no rich-text editor, so Joinery builds this one from the nearest shadcn parts. The
box is an Input Group, with the toolbar as its block-start addon. The document is where its
textarea would be.

The toolbar's text style is a Dropdown Menu. The marks and blocks are toggles in the look of
Toggle Group items, and undo and redo are ghost Buttons. Each control has a Tooltip with its name and shortcut, and Separators
divide the groups. The editor follows the style, base colour and radius that you pick, as those
parts do.

<Example @name="rich-text-editor-demo" @title="Rich Text Editor" />

## Installation

Rich Text Editor is an add-on, so it comes in its own package. Its dependency is Tiptap's
StarterKit. Its peers, Tiptap's core and ProseMirror, go beside it:

```bash
pnpm add @ember-joinery/tiptap @ember-joinery/ember @tiptap/core @tiptap/pm
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

Keep `@tiptap/core`, `@tiptap/pm` and any Tiptap extensions that you add on the version that
`@tiptap/starter-kit` has. Then the app loads one copy of ProseMirror. The add-on ships no CSS of
its own. Joinery's `joinery.css` (or any of its styles) styles its parts, as it does every
component. Import that once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { RichTextEditor } from '@ember-joinery/tiptap'
```

## Usage

```gts
<RichTextEditor
  @value={{this.body}}
  @onValueChange={{this.setBody}}
  @placeholder="Write something"
/>
```

The editor stores HTML. Select some text. Then press a toolbar button, or type a shortcut. For
example, `Ctrl`/`⌘`+`B` gives bold, `## ` at the start of a line gives a heading, and `- ` gives a
list. Each toggle shows whether its formatting is active at the cursor (`aria-pressed`). The text
style menu shows the style there.

The value works controlled or uncontrolled (`@value`, `@defaultValue`, `@onValueChange`). An
empty editor stores `''`, so a required check works as it does for a textarea. A new `@value`
from outside (a reset, a record reloading) replaces the document, and does not call
`@onValueChange`. When the editor's own value comes back, nothing changes, so the cursor never
resets as the user types. StarterKit keeps an empty paragraph after a last heading or list, so
there is somewhere to type. The value does not include it.

In a Field, give the editor an `@id`, and give the FieldLabel a `for`. The label names the
document (as its `aria-labelledby`, since a `<label>` names no `div`). A press on the label
focuses the document. `@describedBy` takes a FieldDescription's or a FieldError's id.

## The toolbar in the template

Give the editor a block, and put `e.Toolbar` in it. The block of `e.Toolbar` gives the tools as
parts, in the order that the toolbar shows them. There is one part for each tool: `tb.BlockType`
(the text style menu), `tb.Bold`, `tb.Italic`, `tb.Underline`, `tb.Strike`, `tb.Code`,
`tb.BulletList`, `tb.OrderedList`, `tb.Blockquote`, `tb.CodeBlock`, `tb.Undo` and `tb.Redo`.
`tb.Group` holds tools that go together. `tb.Separator` divides two groups.

Put a button of your own between two tools. It joins the tab stop and the arrow keys of the
toolbar, with no more code. `e.editor` is the Tiptap editor, so your button can run a command.

```gts
<RichTextEditor @value={{this.body}} @onValueChange={{this.setBody}} as |e|>
  <e.Toolbar as |tb|>
    <tb.Group><tb.Bold /><tb.Italic /></tb.Group>
    <tb.Separator />
    <Button
      @variant="ghost"
      @size="icon-sm"
      aria-label="Clear formatting"
      {{on "click" (fn clearFormatting e.editor)}}
    >
      <Icon @icon={{RemoveFormatting}} />
    </Button>
  </e.Toolbar>
</RichTextEditor>
```

<Example @name="rich-text-editor-toolbar" @title="The toolbar in the template, with a button of your own" />

### The default toolbar

Without a block, the editor shows every tool in four groups, with a Separator between each two.
`@toolbar` lists the tools of this default toolbar, in its order of groups. The groups are
`block-type` (the text style menu), then `bold`, `italic`, `underline`, `strike` and `code`, then
`bullet-list`, `ordered-list`, `blockquote` and `code-block`, then `undo` and `redo`.
`@toolbar={{false}}` hides the toolbar. `<e.Toolbar />` with no block also shows the tools of
`@toolbar`. The default toolbar renders the same parts as the block.

## Storing JSON

With `@output="json"` the editor stores Tiptap's JSON document, and `null` when it is empty.

`toPlainText`, also from `@ember-joinery/tiptap`, reads HTML and JSON alike. Use it to check that
a document says something, as this comment box does. Its toolbar has three tools, in two groups.

<Example @name="rich-text-editor-json" @title="A comment box: three buttons, stored as JSON" />

## Text styles

The text style menu applies a paragraph or a heading to the blocks at the cursor. Its trigger
shows the style there. `@headingLevels` picks the headings that it offers (`[1, 2, 3]` by
default). The trigger still names a pasted heading of another level. After a choice, focus goes
back to the document. Escape sends focus back to the trigger.

## Tiptap's own

`@starterKit` takes StarterKit's options (`{ heading: { levels: [2, 3] }, link: false }`).
`@extensions` takes more Tiptap extensions, after StarterKit. The component reads both once, when
it creates the editor. `@onCreate` gives you the Tiptap editor when the component creates it,
before the editor mounts. Use it for commands that the toolbar does not have.

```gts
import Highlight from '@tiptap/extension-highlight'

const extensions = [Highlight]

<RichTextEditor @extensions={{extensions}} @onCreate={{this.keepEditor}} />
```

## Read-only and disabled

`@readonly` shows the document without its toolbar. The user can read, select and copy it, but
cannot change it (`aria-readonly`). `@disabled` takes the document out of the tab order, and
disables every control. It also dims the box, as for a disabled input group.

<Example @name="rich-text-editor-disabled" @title="Read-only and disabled" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, the editor lays out
from right to left (see [Direction](/primitives/direction.md)). The toolbar runs from the right.
Its arrow keys flip. The document's text, lists and quotes start on the right. Every string is an
argument: `@labels` names the toolbar, its controls and the text styles.

<Example @name="rich-text-editor-rtl" @title="RTL" @dir="rtl" />

## API Reference

### RichTextEditor

| Argument         | Type                             | Default       | What it does                                                                  |
| ---------------- | -------------------------------- | ------------- | ----------------------------------------------------------------------------- |
| `@value`         | `string \| JSONContent \| null`  |               | The document, controlled; a new value replaces what is in the editor          |
| `@defaultValue`  | `string \| JSONContent \| null`  | `''`          | The document it starts with, uncontrolled                                     |
| `@onValueChange` | `(value) => void`                |               | Called with the document after each change                                    |
| `@output`        | `'html' \| 'json'`               | `'html'`      | Stores an HTML string (`''` when empty), or Tiptap's JSON (`null` when empty) |
| `@toolbar`       | `RichTextTool[] \| false`        | every control | The tools of the default toolbar, in their groups; `false` hides it           |
| `@headingLevels` | `(1 \| 2 \| 3 \| 4 \| 5 \| 6)[]` | `[1, 2, 3]`   | The headings the text style menu offers                                       |
| `@starterKit`    | `Partial<StarterKitOptions>`     |               | StarterKit's options; read once                                               |
| `@extensions`    | `Extensions`                     |               | More Tiptap extensions, after StarterKit; read once                           |
| `@onCreate`      | `(editor: Editor) => void`       |               | Called once with the Tiptap editor                                            |
| `@placeholder`   | `string`                         |               | What an empty document shows (`aria-placeholder`)                             |
| `@disabled`      | `boolean`                        | `false`       | Not editable or focusable, every control disabled, the box dimmed             |
| `@readonly`      | `boolean`                        | `false`       | Readable but not editable (`aria-readonly`), with no toolbar                  |
| `@invalid`       | `boolean`                        | `false`       | `aria-invalid` on the document, and the Input Group's destructive border      |
| `@required`      | `boolean`                        | `false`       | `aria-required` on the document                                               |
| `@id`            | `string`                         | its own       | The document's `id`, which a `<FieldLabel for>` names                         |
| `@label`         | `string`                         |               | The document's `aria-label`, when no label names it                           |
| `@labelledBy`    | `string`                         |               | The document's `aria-labelledby`, in place of a `<label for>`                 |
| `@describedBy`   | `string`                         |               | The document's `aria-describedby`, such as a FieldDescription's id            |
| `@labels`        | `Partial<RichTextLabels>`        | English       | The names of the toolbar, its controls and the text styles                    |
| `@name`          | `string`                         |               | Its name, for `RichTextEditorHarness` (`data-test-jn-name`)                   |

It takes attributes on its element, `class` included. Its block gets `e.Toolbar` and `e.editor`
(the Tiptap editor). `@labels` takes `toolbar` (`Formatting`),
`blockType` (`Text style`), `paragraph` (`Paragraph`) and `heading` (`level => 'Heading 2'`). It
also takes one label for each control, by its name: `bold`, `italic`, `underline`, `strike`
(`Strikethrough`), `code`, `bullet-list` (`Bulleted list`), `ordered-list` (`Numbered list`),
`blockquote` (`Quote`), `code-block` (`Code block`), `undo` and `redo`. The package also exports
`RichTextValue`, `RichTextTool`, `RichTextLabels`, `HeadingLevel`, `DEFAULT_TOOLBAR`,
`RichTextEditorYield`, `RichTextToolbarParts` and `toPlainText(value)`.

### e.Toolbar

| Part                                                               | What it is                                                   |
| ------------------------------------------------------------------ | ------------------------------------------------------------ |
| `e.Toolbar`                                                        | The toolbar. With no block, it shows the tools of `@toolbar` |
| `tb.BlockType`                                                     | The text style menu                                          |
| `tb.Bold`, `tb.Italic`, `tb.Underline`, `tb.Strike`, `tb.Code`     | The toggles of the marks                                     |
| `tb.BulletList`, `tb.OrderedList`, `tb.Blockquote`, `tb.CodeBlock` | The toggles of the blocks                                    |
| `tb.Undo`, `tb.Redo`                                               | The history buttons                                          |
| `tb.Group`                                                         | A `group` around tools that go together                      |
| `tb.Separator`                                                     | A vertical Separator between two groups                      |

Each part takes attributes on its element. A button of your own in the toolbar joins its tab stop
and its arrow keys.

### Data attributes

| Part        | Attribute            | Value                                                                |
| ----------- | -------------------- | -------------------------------------------------------------------- |
| root        | `class`              | `jn-rich-text-editor jn-input-group`                                 |
| root        | `data-slot`          | `rich-text-editor`                                                   |
| root        | `data-disabled`      | `true` while `@disabled`                                             |
| root        | `data-test-jn`       | `rich-text-editor`                                                   |
| toolbar     | `role`               | `toolbar`, named by `@labels.toolbar`, controlling the document      |
| toolbar     | `data-slot`          | `rich-text-editor-toolbar` (with `data-align="block-start"`)         |
| toolbar     | `data-test-jn-part`  | `toolbar`                                                            |
| a control   | `data-test-jn-value` | its name: `block-type`, `bold`, …, `redo`                            |
| a toggle    | `data-state`         | `on` or `off`, as a Toggle Group item's, while its tooltip opens too |
| a toggle    | `aria-pressed`       | whether its mark or block is active at the cursor                    |
| a control   | `aria-keyshortcuts`  | Tiptap's shortcut for it: `Control+B` (`Meta+B` on Apple's systems)  |
| undo, redo  | `aria-disabled`      | `true` with nothing to undo or redo                                  |
| a group     | `data-test-jn-part`  | `group`, with `role="group"`                                         |
| a separator | `data-test-jn-part`  | `separator`                                                          |
| document    | `role`               | `textbox`, `aria-multiline="true"`                                   |
| document    | `data-slot`          | `input-group-control`, as an Input Group's control                   |
| document    | `data-empty`         | present while it is one empty line, which shows the placeholder      |
| document    | `data-test-jn-part`  | `content`                                                            |

## Keyboard interactions

| Key                             | What it does                                                                         |
| ------------------------------- | ------------------------------------------------------------------------------------ |
| `Tab`                           | Moves into the toolbar, on the control last focused, then the document               |
| `ArrowRight`, `ArrowLeft`       | In the toolbar, the next or previous control (flipped right to left), wrapping round |
| `Home`, `End`                   | In the toolbar, the first or last control                                            |
| `Enter`, `Space`                | On a toggle or button, presses it; focus stays in the toolbar                        |
| `ArrowDown`, `Enter`, `Space`   | On the text style trigger, opens its menu                                            |
| `Ctrl`/`⌘` + `B`, `I`, `U`, `E` | Bold, italic, underline, code                                                        |
| `Ctrl`/`⌘` + `Shift` + `S`      | Strikethrough                                                                        |
| `Ctrl`/`⌘` + `Shift` + `8`, `7` | A bulleted or numbered list                                                          |
| `Ctrl`/`⌘` + `Shift` + `B`      | A quote                                                                              |
| `Ctrl`/`⌘` + `Alt` + `C`        | A code block                                                                         |
| `Ctrl`/`⌘` + `Alt` + `0`–`6`    | A paragraph, or a heading of that level                                              |
| `Ctrl`/`⌘` + `Z`, `Shift` + `Z` | Undo, redo                                                                           |

The toolbar is WAI-ARIA's toolbar pattern: one tab stop, the arrow keys between its controls.
Tiptap's StarterKit also has markdown shortcuts as you type: `# ` to `###### ` for a heading,
`- ` or `* ` for a list, `1. ` for a numbered one, `> ` for a quote, ` ``` ` for a code block.

## Accessibility

- The document is a multi-line `textbox`. Its `<FieldLabel for>` (as `aria-labelledby`),
  `@label` or `@labelledBy` names it, and `@describedBy` describes it. It has `aria-invalid`,
  `aria-required`, `aria-readonly`, `aria-disabled` and `aria-placeholder`, as its arguments set.
- The toolbar is a `toolbar` named `Formatting`, which `aria-controls` the document. Its toggles
  are named `aria-pressed` buttons. A button of your own in the toolbar takes part in its one tab
  stop and its arrow keys. Give it a name (`aria-label`) when it shows only an icon. Each toggle has its shortcut in `aria-keyshortcuts`, and also
  in its description while its tooltip is open. With nothing to undo or redo, undo and redo are
  `aria-disabled` but stay focusable. So the toolbar keeps its shape.
- A pointer press on a control keeps focus, and the selection, in the document. From the
  keyboard, focus stays on the control, so a keyboard user can press several controls in a row.
- The text style trigger's name says what it is for and what it shows (`Text style: Heading 2`).
  So its visible text is in its name.
- The HTML is whatever Tiptap's schema allows, but it is still user input. Sanitize it on the
  server before you render it anywhere else.

## Testing

`RichTextEditorHarness`, from `@ember-joinery/tiptap/test-support`, reads the document and the
toolbar, and presses the toolbar's controls as a user does. Text goes in through Tiptap's
commands, because ProseMirror does not type what synthetic key events ask for. A shortcut is a
real key press, which the keymaps handle. Each example's **Test** tab uses it.

```ts
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'

const body = new RichTextEditorHarness('body')
await body.typeText('Shipping today')
await body.selectAll()
await body.press('bold')
await body.read('isActive', 'bold').should.be.true()
await body.read('html').should.equal('<p><strong>Shipping today</strong></p>')
await body.setBlockType('Heading 2')
await body.pressShortcut('z') // undo
```

| Member                                                             | What it is                                                                                           |
| ------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------- |
| `content`                                                          | The document's element                                                                               |
| `editor`                                                           | The Tiptap editor behind it                                                                          |
| `html`, `json`, `text`                                             | The document as it is stored (HTML), as Tiptap's JSON, as text                                       |
| `isEmpty`, `placeholder`                                           | Whether it is one empty line, and what it shows then                                                 |
| `label`, `description`                                             | The document's accessible name and description                                                       |
| `isEditable`, `isDisabled`, `isReadonly`, `isInvalid`, `isFocused` | Its state, from the DOM and ARIA                                                                     |
| `focus()`, `blur()`                                                | Focuses the document, or takes focus off it                                                          |
| `typeText(text)`                                                   | Puts text in at the cursor (at the end, if the document is not focused)                              |
| `setContent(html)`                                                 | Replaces the document                                                                                |
| `selectAll()`, `moveCursor(to)`                                    | Selects it all, or puts the cursor at `start`, `end` or a position                                   |
| `pressShortcut(key, modifiers)`                                    | Presses Ctrl (⌘ on Apple's systems) and a key on the document                                        |
| `toolbar`, `toolbarLabel`                                          | The toolbar (or `null`) and its name                                                                 |
| `tools`, `separators`                                              | The controls' names in order (a button of your own by its name), and how many Separators divide them |
| `tool(name)`, `toolLabel(name)`, `toolShortcut(name)`              | A control, its name and its `aria-keyshortcuts`                                                      |
| `isActive(name)`, `active`                                         | Whether a toggle is pressed, and the ones that are                                                   |
| `isToolDisabled(name)`                                             | Whether a control cannot be pressed now (disabled or `aria-disabled`)                                |
| `press(name)`                                                      | Presses a control                                                                                    |
| `tabStop`, `focusedTool`                                           | The control Tab lands on, and the one focused                                                        |
| `focusTool(name)`, `pressKey(key)`                                 | Focuses a control; presses a key on the focused one                                                  |
| `hoverTool(name)`, `unhoverTool(name)`, `tooltip(name)`            | Opens and closes a control's tooltip, and reads it                                                   |
| `blockType`, `blockTypes()`                                        | The text style at the cursor, and the ones the menu offers                                           |
| `setBlockType(label)`                                              | Applies a text style through the menu                                                                |
| `blockTypeMenu`                                                    | The menu's [`DropdownMenuHarness`](/components/dropdown-menu.md)                                     |

## Built on

[Tiptap](https://tiptap.dev) 3: its core `Editor`, mounted on the document's element, and its
StarterKit. The editor keeps StarterKit's keyboard shortcuts and markdown input rules. The
toolbar only runs Tiptap's commands (`toggleBold`, `setHeading`, `undo`…) and reads `isActive`
and `can()`. So an extension that you add works at once from the keyboard and through
`@onCreate`'s editor.

Formwright's `@ember-formwright/tiptap` offers the same as the `rich-text` control. Rich Text
Editor is the standalone component, for use without a form library. The examples on this page
port Formwright's guide examples for it.
