---
'@ember-joinery/data-table': minor
---

The data table runs on Lattice, so there is one table engine on the bench.

- The engine is `@ember-lattice/core`, Lattice's port of TanStack Table v9's core (9.3.1), in place of `@tanstack/table-core`. The API stays: `createTable()`, `tableState()`, `emberReactivity()`, `FlexRender`, `flexComponent()`, `DataTable` and `DataTableHarness` work as before. `@ember-joinery/data-table` (and its `table-core` module) re-exports `@ember-lattice/core`, which has the same names, options and state as `@tanstack/table-core`, and some more.
- New: a `DataTable` with `@table`, a `@label` and no block renders its table in Lattice's virtual grid, `LatticeGrid`. `@rowHeight` sets the grid's row height. The grid needs the styles of `@ember-lattice/theme` (`@import '@ember-lattice/theme/lattice.css'`) and a parent with a height. It shows a column's value with `meta.lattice.format` or `meta.lattice.cell`, not with the column's `cell`. Test it with `GridHarness` from `@ember-lattice/test-support`.

To migrate:

- If you import from `@tanstack/table-core` next to `@ember-joinery/data-table`, import from `@ember-joinery/data-table` (or `@ember-lattice/core`) in its place. Then the types and the features come from one engine. After that, you can remove `@tanstack/table-core` from your app.
- `@ember-joinery/data-table` exports `FlexRender`, the component, as before. The engine also has a `FlexRender` function and a `flexRender` function. The subpath `@ember-joinery/data-table/table-core` exports those engine functions, so import the component from `@ember-joinery/data-table` or `@ember-joinery/data-table/components/flex-render`.
- A `DataTable` with a block, and a `DataTable` with `@data` (the template form), are the same as before. You do not have to change them.
