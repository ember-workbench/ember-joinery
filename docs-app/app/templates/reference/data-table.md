# @ember-joinery/data-table

shadcn/ui's Data Table for Ember, on the Lattice engine (`@ember-lattice/core`, a port of TanStack Table's framework-agnostic core). Give `DataTable` the rows as `@data`, and declare the columns in its block with `t.Column`. The upstream shape stays: `createTable()`, `FlexRender`, and `DataTable` around a table that you build. With `@table`, a `@label` and no block, `DataTable` renders its table in Lattice's `LatticeGrid`. It is an opt-in add-on. Its harness is in `@ember-joinery/data-table/test-support`. Its `table-core` module re-exports the API of the engine, which is TanStack Table's.

```bash
pnpm add @ember-joinery/data-table @ember-joinery/ember
```

The [Data Table](/components/data-table.md) page shows it in use.

The guide generates this reference from the package's type declarations. Each module below is a
file of the package. Import each export from `@ember-joinery/data-table` (and each harness from `@ember-joinery/data-table/test-support`).

<PackageReference @package="@ember-joinery/data-table" />
