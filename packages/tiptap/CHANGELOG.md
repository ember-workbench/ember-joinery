# @ember-joinery/tiptap

## 2.6.1

### Patch Changes

- 4173e31: The rail of the `Sidebar` has `type="button"`. In a `<form>`, a click on the rail no longer sends the
  form. The document of the `RichTextEditor` has `role="textbox"` before the editor starts, so a page
  from the server has the role too.
- Updated dependencies [4173e31]
  - @ember-joinery/ember@2.6.1
  - @ember-joinery/primitives@2.6.1
  - @ember-joinery/test-support@2.6.1

## 2.6.0

### Patch Changes

- Updated dependencies [5cde341]
  - @ember-joinery/ember@2.6.0
  - @ember-joinery/test-support@2.6.0
  - @ember-joinery/primitives@2.6.0

## 2.5.0

### Patch Changes

- Updated dependencies [e639a7a]
- Updated dependencies [fd47ec7]
- Updated dependencies [e639a7a]
- Updated dependencies [e639a7a]
- Updated dependencies [c9fcee8]
- Updated dependencies [499874c]
- Updated dependencies [e639a7a]
- Updated dependencies [499874c]
- Updated dependencies [fd47ec7]
- Updated dependencies [5ca0417]
  - @ember-joinery/primitives@2.5.0
  - @ember-joinery/ember@2.5.0
  - @ember-joinery/test-support@2.5.0

## 2.4.0

### Patch Changes

- Updated dependencies [fd770a5]
- Updated dependencies [fd770a5]
  - @ember-joinery/ember@2.4.0
  - @ember-joinery/primitives@2.4.0
  - @ember-joinery/test-support@2.4.0

## 2.3.0

### Patch Changes

- Updated dependencies [89e582f]
- Updated dependencies [72655c4]
  - @ember-joinery/ember@2.3.0
  - @ember-joinery/primitives@2.3.0
  - @ember-joinery/test-support@2.3.0

## 2.2.0

### Patch Changes

- Updated dependencies [e5e925a]
- Updated dependencies [9d7f1d9]
  - @ember-joinery/primitives@2.2.0
  - @ember-joinery/ember@2.2.0
  - @ember-joinery/test-support@2.2.0

## 2.1.0

### Patch Changes

- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [f59c90e]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
  - @ember-joinery/ember@2.1.0
  - @ember-joinery/primitives@2.1.0
  - @ember-joinery/test-support@2.1.0

## 2.0.0

### Minor Changes

- 50c23df: `RichTextEditor` yields `e.Toolbar` and `e.editor`. The block of `e.Toolbar` gives the tools as
  parts, in template order: `tb.BlockType`, `tb.Bold`, `tb.Italic`, `tb.Underline`, `tb.Strike`,
  `tb.Code`, `tb.BulletList`, `tb.OrderedList`, `tb.Blockquote`, `tb.CodeBlock`, `tb.Undo` and
  `tb.Redo`, with `tb.Group` and `tb.Separator`. A button of the app between two tools joins the
  tab stop and the arrow keys of the toolbar. `@toolbar` stays for the default toolbar, which now
  renders the same parts. A group of the default toolbar is now a `group` element with
  `data-slot="rich-text-editor-group"`, in place of a Toggle Group. Its toggles keep the look of
  Toggle Group items. The groups now have a gap of one step, so undo and redo are one step apart.

  `RovingFocus` (`@ember-joinery/primitives/roving-focus`) gets `adopt(element)`, which makes an
  element an item without the `item` modifier, and `isItem(element)`.

### Patch Changes

- 26f54c4: The homepage and the docs links are now on https://ember-workbench.dev/.
- Updated dependencies [23d3bca]
- Updated dependencies [23d3bca]
- Updated dependencies [50c23df]
- Updated dependencies [26f54c4]
- Updated dependencies [50c23df]
- Updated dependencies [23d3bca]
- Updated dependencies [48e66e2]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
- Updated dependencies [23d3bca]
  - @ember-joinery/ember@2.0.0
  - @ember-joinery/primitives@2.0.0
  - @ember-joinery/test-support@2.0.0

## 1.1.0

### Patch Changes

- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
  - @ember-joinery/ember@1.1.0
  - @ember-joinery/test-support@1.1.0
  - @ember-joinery/primitives@1.1.0

## 1.0.1

### Patch Changes

- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
  - @ember-joinery/primitives@1.0.1
  - @ember-joinery/ember@1.0.1
  - @ember-joinery/test-support@1.0.1

## 1.0.0

### Major Changes

- a73065d: `@ember-joinery/tiptap` is a new opt-in add-on, on Tiptap 3 and its StarterKit:
  `RichTextEditor`, a rich-text editor in shadcn's look. Its box is an Input Group, with the
  toolbar as its block-start addon and the document where its textarea would be. The toolbar is
  WAI-ARIA's toolbar (one tab stop, the arrow keys, Home and End between its controls, flipped
  right to left): a Dropdown Menu for the text style (a paragraph or a heading, of
  `@headingLevels`), Toggle Group items for bold, italic, underline, strikethrough and code and
  for lists, quotes and code blocks, and ghost Buttons for undo and redo (`aria-disabled` with
  nothing to do), each with a Tooltip naming it and its shortcut (in `aria-keyshortcuts` too), and
  Separators between the groups; `@toolbar` picks the controls. A press with the pointer keeps
  the document's focus and selection; from the keyboard, focus stays in the toolbar. It stores
  HTML, or Tiptap's JSON with `@output="json"` (`''` or `null` when empty), controlled or not
  (`@value`, `@defaultValue`, `@onValueChange`); a new `@value` replaces the document without a
  change. The document is a multi-line `textbox` that a `<FieldLabel for>` names; it takes
  `@placeholder`, `@disabled`, `@readonly` (no toolbar), `@invalid`, `@required` and
  `@describedBy`, and `@starterKit`, `@extensions` and `@onCreate` reach Tiptap. Every string is an
  argument (`@labels`). `toPlainText()` reads HTML and JSON alike. Its `/test-support` has
  `RichTextEditorHarness`. `@ember-joinery/ember`'s style sheets style its parts (the editor's
  type, the toolbar's wrapping); nothing in the core packages imports it.

### Minor Changes

- 17c5b5c: The add-ons' built-in strings go through the app's translator, each package's in its own
  `<package>/messages`: Carousel's role descriptions, slide names (`{index} of {count}`) and step
  buttons; Code Block's Copy and Copied; File Upload's prompt, hint, drop label, its rejected,
  left-out, remove, retry and progress names, Upload failed and `FILE`; Phone Input's country
  picker's name; Power Calendar's month buttons, its calendars' names and the pickers' placeholder,
  trigger names and range (`{from} – {to}`); the Rich Text Editor's toolbar, text styles,
  tools and its shortcuts' Ctrl, Shift and Alt. An argument still wins. File Upload's, Phone Input's and Power Calendar's `@locale`
  default to the translator's. Chart and Data Table show no strings of their own.

### Patch Changes

- a53c07b: Type checks in package source use `@sindresorhus/is` (`isString`, `isFunction`, …) instead of `typeof`, and a lint rule keeps it that way. `@sindresorhus/is` is a new runtime dependency, so `ember-joinery add` now installs it into the app for most components, `icon` included. `isNumber` rejects `NaN`, so a `NaN` reaching a numeric check now takes the non-number branch.
- a73065d: Every package's tarball carries Joinery's `LICENSE.md` and `NOTICE`, with the licences and
  notices of what it ports (shadcn/ui, ember-primitives, sonner, recharts and the rest), copied in
  from the repository's root by the package's `prepack`.
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [17c5b5c]
- Updated dependencies [17c5b5c]
- Updated dependencies [99eab0c]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
  - @ember-joinery/primitives@1.0.0
  - @ember-joinery/ember@1.0.0
  - @ember-joinery/test-support@1.0.0
