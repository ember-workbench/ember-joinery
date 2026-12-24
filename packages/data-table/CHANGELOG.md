# @ember-joinery/data-table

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

- 50c23df: Add the template form of the data table. Give the rows as `@data`, and declare the columns in
  the block with `<t.Column>` and `<t.SelectionColumn>`. The data table makes its TanStack table
  from the declarations, and renders it with Joinery's Table. A `<:cell>` or `<:header>` block
  gives the content of a column, and a `@sortable` column keeps its sort button and `aria-sort`.
  `@format`, `@align`, `@size`, `@filter`, `@hideable`, `@initialState`, `@state`,
  `@onStateChange`, `@getRowId` and `@features` configure the table, and `defaultFeatures` is the
  feature set of upstream's demo. The `<:toolbar>`, `<:footer>`, `<:empty>` and `<:bodyEnd>`
  blocks hold the parts around the table. `@table` with `createTable()` stays the upstream shape.
  `@ember-joinery/ember` adds the styles of the parts that the data table renders.

  `DataTableHarness` gets `scrollToEnd()`. It scrolls the last row into view, and again while more
  rows come in, so a test can drive a sentinel in `<:bodyEnd>` that loads the next page.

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

- a73065d: `@ember-joinery/data-table` is a new add-on: shadcn's Data Table, on TanStack Table v9's
  framework-agnostic `@tanstack/table-core`. `createTable()` is upstream's `useTable` for Ember: a
  table whose state lives in tracked atoms on Ember's autotracking (`emberReactivity()`), which
  reads its options again from a function whenever what that reads changes, and whose rows',
  cells', columns' and headers' methods come bound, so templates can call them. `tableState()`
  owns a slice of state (upstream's `useState`), `FlexRender` (also `table.FlexRender`) renders a
  column's header, cell or footer from a string, a function or a component (`flexComponent()`),
  and `DataTable` is the element around a table, yielding `head`, `row`, `filter`, `previousPage`,
  `nextPage` and `viewOptions` modifiers that mark its parts; `head` gives each header cell its
  sort in `aria-sort`, which upstream's leave out. Everything `@tanstack/table-core` exports comes
  through too. Its `/test-support` has `DataTableHarness` (rows, columns, sort, filter, pages,
  selection and column visibility), and `settled()` waits for the auto-resets a table puts off
  until after a render.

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
