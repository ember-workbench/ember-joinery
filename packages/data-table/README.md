# @ember-joinery/data-table

shadcn/ui's [Data Table](https://ui.shadcn.com/docs/components/radix/data-table) for Ember, an
opt-in add-on to [Joinery](https://ember-workbench.dev/joinery/): sorting, filtering,
pagination, row selection and column visibility, on [TanStack Table](https://tanstack.com/table)
v9's framework-agnostic core, `@tanstack/table-core`.

```bash
npm install @ember-joinery/data-table @ember-joinery/ember @switchyard-ts/core @switchyard-ts/ember @real-enums/core
```

Give `DataTable` the rows as `@data`, and declare the columns in its block. The data table makes
its TanStack table from the declarations, and renders it with Joinery's Table:

```gts
import { Badge } from '@ember-joinery/ember'
import { DataTable } from '@ember-joinery/data-table'

const usd = (amount: number) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(amount)

<template>
  <DataTable @data={{@payments}} @name="payments" as |t|>
    <t.SelectionColumn />
    <t.Column @id="status" @label="Status">
      <:cell as |c|><Badge @variant="outline">{{c.value}}</Badge></:cell>
    </t.Column>
    <t.Column @id="email" @label="Email" @sortable={{true}} @filter="includesString" />
    <t.Column @id="amount" @label="Amount" @format={{usd}} @align="end" />
  </DataTable>
</template>
```

- `t.Column` declares a column: `@id`, `@label`, `@field` or `@value`, `@size`, `@sortable`,
  `@hideable`, `@filter`, `@format` and `@align`. Its `<:cell as |c|>` block gets `c.value`,
  `c.row`, `c.column` and `c.table`. Its `<:header as |h|>` block gets `h.label` and `h.column`.
- `t.SelectionColumn` declares the column of checkboxes that select the rows.
- `<:columns>`, `<:toolbar>`, `<:footer>`, `<:empty>` and `<:bodyEnd>` are the blocks around the
  table: the declarations, a filter and the column menu, the pagination, the text for no rows, and
  a last row for a sentinel that loads more.
- `defaultFeatures` are the features without `@features`: sorting, filtering, pagination, row
  selection and column visibility. `@initialState`, `@state` and `@onStateChange` give the state.

The upstream shape stays, for a port of upstream's guide and for columns that an app makes from
data. Give `DataTable` a table from `createTable()` as `@table`, and write the table in its block:

- `createTable()`, upstream's `useTable`: a TanStack table whose state Ember tracks, so a
  template that reads it re-renders when what it read changes. Its rows', cells', columns' and
  headers' methods come bound, so templates can call them (`{{(row.getIsSelected)}}`).
- `tableState()`, upstream's `React.useState` for a slice of table state you own.
- `FlexRender` (and `table.FlexRender`), which renders a column's header or cell: a string, a
  function of its context, or a component (`flexComponent(StatusCell)`).
- `DataTable`, the element around the table, whose modifiers mark its parts for the harness and
  give its header cells `aria-sort`.
- Everything `@tanstack/table-core` exports, so a table imports from one place.

It ships no CSS of its own: Joinery's Table, Input, Checkbox, Button and Dropdown Menu, which
`@ember-joinery/ember`'s `joinery.css` styles, make up the table.

Its harness, `DataTableHarness`, is in `@ember-joinery/data-table/test-support`: it reads the
rows, the columns and their sort, the selection, the filter and the pages, and works them as a
user does.

Full documentation: the Data Table page of the guide at
**https://ember-workbench.dev/joinery/guide/**. Design and examples ported from
[shadcn/ui](https://ui.shadcn.com/) (MIT), on [TanStack Table](https://tanstack.com/table)
(MIT).
