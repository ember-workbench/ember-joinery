# @ember-joinery/code-block

## 2.6.1

### Patch Changes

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

### Minor Changes

- 9d7f1d9: `<CodeBlock @variants>` shows one example in named variants, such as stock Ember and Veneer. A
  toggle (a Joinery `ToggleGroup`) selects the variant. The block shows the note and the code of
  the chosen variant, and its copy button copies that code. `localStorage` keeps the choice under
  `CODE_VARIANT_KEY` (`workbench:code-variant`). Thus all blocks on the page switch together, and a
  choice in another tab switches them too. Without a saved choice, the block shows the first
  variant. `@variantsLabel` gives the toggle its accessible name (default "Code variant").

  `CodeBlockHarness` gets `variantToggle`, `variantNames`, `variantLabels`, `selectedVariant`,
  `variantNote`, `variantToggleLabel` and `selectVariant()`. `joinery.css` styles the note and the
  toggle (`jn-code-block-note`, `jn-code-block-variants`).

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

### Patch Changes

- 26f54c4: The homepage and the docs links are now on https://ember-workbench.dev/.
- 23d3bca: The packages accept Harnessed 0.11 and Switchyard 0.8, and keep the versions that they accepted
  before:

  - `@ember-joinery/test-support`: `@harnessed-ts/core` and `@harnessed-ts/ember` are
    `>=0.10.0 <0.12.0` (before, `^0.10.0`).
  - `@ember-joinery/primitives`, `code-block`, `file-upload` and `power-calendar`:
    `@switchyard-ts/core` and `@switchyard-ts/ember` are `>=0.3.0 <0.9.0` (before, `^0.3.0`).

  The gate ran with Harnessed 0.11.0 and Switchyard 0.8.0. A range that keeps the old versions
  lets an app move to the new ones when it is ready. It also lets the app keep one copy of each
  package.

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

- 2b887bf: Avatar image loading and fallback delay, scroll area scrollbar visibility, and the code block's copy button now run on Switchyard statecharts. Nothing changes in how they behave.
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

- a73065d: `@ember-joinery/code-block` is a new add-on: shadcn's Code Block, for code, terminal output and
  diffs. `CodeBlock` yields a header, title, actions, a copy button, the content and its lines,
  with line numbers (from any `@startLine`), wrapping, highlighted and diff lines, a `sm` size and a
  `destructive` variant. `highlightedCode` highlights with Shiki's JavaScript engine, loading Shiki
  and each language on first use, tokenizing only the new lines as code streams in, and rendering
  ANSI colours; `highlightCode`, `registerLanguage` and `configureHighlighter` go with it. Its
  `/test-support` has `CodeBlockHarness` and `setupClipboard()`. `@ember-joinery/ember`'s style
  sheets style its parts.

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
