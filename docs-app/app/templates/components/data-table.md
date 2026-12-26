# Data Table

Tables and datagrids on TanStack Table. Declare the columns in the template.

<Example @name="data-table-demo" @title="Data Table" @align="start" />

## Introduction

Give `<DataTable />` the rows as `@data`. Declare each column in its block with `<t.Column>`. The
data table makes a TanStack table from these declarations. Then it renders the table with
Joinery's `<Table />`. You write no JS table, no column array and no component for each cell.

The template is the configuration. The arguments of a column give its value, its sort, its filter
and its visibility. Its `<:cell>` and `<:header>` blocks give its content. The blocks around the
table give the filter, the column menu and the pagination.

Upstream's page is a guide to build your own data table on TanStack Table. That shape still works
in Joinery. [Build the table yourself (upstream shape)](#build-the-table-yourself-upstream-shape)
follows upstream's guide step by step. Use it when you port a table from shadcn/ui, or when your
app makes its columns from data.

`@ember-joinery/data-table` is the Ember half of TanStack Table. `DataTable` renders the table, or
the element around a table that you build. `DataTableHarness` drives both forms. `createTable()`
makes TanStack Table v9's framework-agnostic core reactive for Ember (upstream's `useTable` does
this in React). The core comes from Lattice's port of it, `@ember-lattice/core`. `FlexRender`
renders the header and the cells of a column in the upstream shape. The same table can also render
in Lattice's virtual grid: see [In a grid](#in-a-grid).

## Installation

1. The `<Table />` component comes with `@ember-joinery/ember`. Import Joinery's CSS once (see
   [Installation](/getting-started/installation.md)).

2. Add the data table add-on. It brings the Lattice engine, a port of TanStack Table's core, with
   it. This guide uses **TanStack Table v9**:

   ```bash
   pnpm add @ember-joinery/data-table @ember-joinery/ember
   ```

   `npx ember-joinery add` cannot copy the source of an add-on package yet
   ([Copy components](/getting-started/copy.md)). Install the package.

It ships no CSS of its own. A data table uses Joinery's Table, Input, Checkbox, Button and Dropdown
Menu, and `joinery.css` styles them. `@ember-joinery/data-table` also exports everything that
`@ember-lattice/core` exports, which is the API of `@tanstack/table-core`. This includes `tableFeatures`, the features and row models,
`createColumnHelper`, the filter and sort functions, and their types. Upstream's examples import all
of it from `@tanstack/react-table` in the same way.

## Usage

```gts
import { DataTable } from '@ember-joinery/data-table'

const usd = (amount: number) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(amount)

<template>
  <DataTable @data={{@model}} @name="payments" as |t|>
    <t.SelectionColumn />
    <t.Column @id="status" @label="Status" />
    <t.Column @id="email" @label="Email" @sortable={{true}} @filter="includesString" />
    <t.Column @id="amount" @label="Amount" @format={{usd}} @align="end" />
  </DataTable>
</template>
```

Put only declarations in this block. The data table renders the block again in the header row and
in each body row, and each declaration renders its own cell there. When you use one of the other
blocks (`<:toolbar>`, `<:footer>`, `<:empty>` or `<:bodyEnd>`), put the declarations in
`<:columns>`.

### Columns

`<t.Column>` declares one column. The columns are in template order. An `{{#if}}` or an `{{#each}}`
adds a column in its place. The column order state of table-core does not move a column: to move
one, move its declaration.

| Argument    | Type                       | Default      | What it is                                                                                            |
| ----------- | -------------------------- | ------------ | ----------------------------------------------------------------------------------------------------- |
| `@id`       | `string`                   |              | The id of the column: the key of its sort, its filter and its visibility, and its name in the harness |
| `@label`    | `string`                   |              | The text of the header. The column menu and the harness read it                                       |
| `@field`    | a key of the row           | `@id`        | The key of the value in each row. A path with dots reads a nested value (`customer.name`)             |
| `@value`    | `(row, index) => unknown`  |              | A function that reads the value from a row, in place of `@field`                                      |
| `@size`     | `number`                   |              | The width of the column, in pixels                                                                    |
| `@sortable` | `boolean`                  | table-core's | Whether the user can sort by the column. With `true`, the header has upstream's sort button           |
| `@hideable` | `boolean`                  | `true`       | Whether the user can hide the column                                                                  |
| `@filter`   | a filter function or name  |              | How a filter matches a value: `"includesString"`, or a function                                       |
| `@format`   | `(value, row) => unknown`  |              | Makes the text of a cell that has no `<:cell>` block                                                  |
| `@align`    | `start`, `center` or `end` | `start`      | Where the header and each cell put their content                                                      |

Each argument is an option of the column definition of table-core. `@field` is `accessorKey`,
`@value` is `accessorFn`, `@label` is `header`, `@sortable` is `enableSorting`, `@hideable` is
`enableHiding`, `@filter` is `filterFn` and `@size` is `size`. So a column in the template sorts,
filters and hides as the same column from `createColumnHelper()` does.

### Cells and headers

A column with no `<:cell>` block shows the text of its value, or the text that `@format` makes.
For other content, give a `<:cell>` block. The block renders in the cell, and the table owns the
cell element.

| Block                | What it gets                                                                                                                                    |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| `<:cell as \|c\|>`   | `c.value`: the value of the cell. `c.row`: the data of the row (an item of `@data`). `c.column`, `c.table`, `c.cell`: the objects of table-core |
| `<:header as \|h\|>` | `h.label`: the `@label` of the column. `h.column`, `h.header`, `h.table`: the objects of table-core                                             |

A `@sortable` column keeps its sort button around the `<:header>` block. A block can read the state
of the row: `c.cell.row.getIsSelected()`.

```gts
<t.Column @id="status" @label="Status">
  <:cell as |c|>
    <Badge @variant="outline" class="capitalize">{{c.value}}</Badge>
  </:cell>
</t.Column>
<t.Column @id="actions" @label="Actions" @sortable={{false}} @hideable={{false}}>
  <:header as |h|><span class="sr-only">{{h.label}}</span></:header>
  <:cell as |c|>
    <Button @variant="ghost" @size="icon-xs" {{on "click" (fn this.open c.row)}}>
      <span class="sr-only">Open {{c.row.id}}</span>
      <Icon @icon={{MoreHorizontal}} />
    </Button>
  </:cell>
</t.Column>
```

Glint types the blocks from the rows of `@data`. When `@data` has payments, `c.row.email` is a
`string`, and `c.row.emial` is an error.

### Select rows

`<t.SelectionColumn />` declares the selection column. The header has a checkbox that selects each
row of the page. Each row has a checkbox that selects the row. A selected row has
`data-state="selected"`.

| Argument          | Default      | What it is                             |
| ----------------- | ------------ | -------------------------------------- |
| `@id`             | `select`     | The id of the column                   |
| `@label`          | `Select`     | The name of the column                 |
| `@selectAllLabel` | `Select all` | The name of the checkbox in the header |
| `@selectRowLabel` | `Select row` | The name of the checkbox in each row   |

### The blocks around the table

| Block                  | Where it renders                                                                              |
| ---------------------- | --------------------------------------------------------------------------------------------- |
| `<:columns as \|t\|>`  | Nowhere. It has the declarations of the columns                                               |
| `<:toolbar as \|dt\|>` | Before the table: for example, a filter and the column menu                                   |
| `<:footer as \|dt\|>`  | After the table: for example, the selected rows and the pagination                            |
| `<:empty>`             | In the body, while no row matches. Default `No results.`                                      |
| `<:bodyEnd>`           | In a last row of the body, over all the columns: for example, a sentinel that loads more rows |

Each block gets the table as `dt.table`. It also gets the modifiers that mark each part for the
harness: `dt.filter`, `dt.viewOptions`, `dt.previousPage` and `dt.nextPage`. `@tableClass` puts an
element with those classes around the table, as upstream's `overflow-hidden rounded-md border`.

```gts
<DataTable @data={{@model}} @tableClass="overflow-hidden rounded-md border">
  <:columns as |t|>
    <t.Column @id="email" @label="Email" @filter="includesString" />
    <t.Column @id="amount" @label="Amount" />
  </:columns>
  <:toolbar as |dt|>
    <Input
      placeholder="Filter emails..."
      @value={{emailFilter dt.table}}
      @onValueChange={{fn filterEmails dt.table}}
      {{dt.filter "email"}}
    />
  </:toolbar>
  <:footer as |dt|>
    <Button
      disabled={{not (dt.table.getCanPreviousPage)}}
      {{on "click" dt.table.previousPage}}
      {{dt.previousPage}}
    >Previous</Button>
    <Button
      disabled={{not (dt.table.getCanNextPage)}}
      {{on "click" dt.table.nextPage}}
      {{dt.nextPage}}
    >Next</Button>
  </:footer>
</DataTable>
```

The methods of the table come bound, so a template calls them as helpers:
`(dt.table.getCanNextPage)`. The Data Table example at the top of the page has the full toolbar
and footer.

### Features and state

Without `@features`, the table has `defaultFeatures`: sorting, column filters, pagination by ten,
column visibility and row selection. These are the features of upstream's example. For a different
set, give `@features` from `tableFeatures()`. To add a feature, spread `defaultFeatures`. In
development, the table warns about a column argument whose feature is not in `@features`.

```ts
import { columnPinningFeature, defaultFeatures, tableFeatures } from '@ember-joinery/data-table'

const features = tableFeatures({ ...defaultFeatures, columnPinningFeature })
```

The table keeps its own state. `@initialState` sets the state at the start. To own a slice of the
state, give it in `@state`, as the `state` option of table-core. The table shows the slice. After
each change, it calls `@onStateChange` with the whole new state. `@getRowId` gives the id of each
row, for its selection and the harness.

```gts
<DataTable
  @data={{@model}}
  @getRowId={{byId}}
  @initialState={{hash pagination=(hash pageIndex=0 pageSize=20)}}
  @state={{hash sorting=this.sorting}}
  @onStateChange={{this.saveState}}
  as |t|
>
  {{! the columns }}
</DataTable>
```

### Load more rows

A sentinel in `<:bodyEnd>` loads the next page when it scrolls into view. The example adds each
page to `@data`. Its features have no pagination, so the table shows all the rows that it has.

<Example @name="data-table-load-more" @title="Load more rows" @align="start" />

### Server rendering

A server render (FastBoot) has no `document`, so the columns cannot declare themselves there. The
table then has no columns. For a server render, give `@table` from `createTable()` (see
[Build the table yourself](#build-the-table-yourself-upstream-shape)).

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, the data table lays out
from right to left (see [Direction](/primitives/direction.md)). The first column is on the right.
The controls around the table get their direction from the nearest `dir`, so they also start on the
right. The example uses `gap-2` and `ms-auto` for its own layout, as upstream's does. These classes
flip with the direction. The selection column takes the Arabic names of its checkboxes, and
`<:empty>` gives the Arabic text for no results.

<Example @name="data-table-rtl" @title="RTL" @dir="rtl" @align="start" />

## Build the table yourself (upstream shape)

Upstream's page shows how to build a data table from TanStack Table and the `<Table />` component.
Joinery keeps that shape. Give `<DataTable />` a table from `createTable()` as `@table`, and write
the markup of the table in its block. The data table then renders only the element around your
table. Use this shape when you port a table from shadcn/ui. Also use it when your app makes its
columns from data, or when each row needs a modifier of its own. For example, the
[Dashboard](/blocks/dashboard.md) block sorts its rows with a drag handle.

Give `@table` or `@data`, not both. In development, a data table with both throws an error.

This example is the Data Table example at the top of the page, in the upstream shape:

<Example @name="data-table-upstream" @title="Build the table yourself" @align="start" />

Each data table or datagrid is unique. Each has its own behavior, its own sorting and filtering
requirements, and its own data source. Upstream does not combine all of these variations into a
single component, because then you lose the flexibility that
[headless UI](https://tanstack.com/table/latest/docs/overview#what-is-headless-ui) provides. The
rest of this section follows upstream's guide. It starts with the basic `<Table />` component and
builds a complex data table from it. It covers these topics:

- [Set up Table Features](#set-up-table-features)
- [Basic Table](#basic-table)
- [Row Actions](#row-actions)
- [Pagination](#pagination)
- [Sorting](#sorting)
- [Filtering](#filtering)
- [Visibility](#visibility)
- [Row Selection](#row-selection)
- [Reusable Components](#reusable-components)

> **Tip:** If you use the same table in multiple places in your app, you can extract it into a
> reusable component.

### Prerequisites

This guide builds a table that shows recent payments. The data looks like this:

```ts
type Payment = {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
}

export const payments: Payment[] = [
  {
    id: '728ed52f',
    amount: 100,
    status: 'pending',
    email: 'm@example.com',
  },
  {
    id: '489e1d42',
    amount: 125,
    status: 'processing',
    email: 'example@gmail.com',
  },
  // ...
]
```

### Project Structure

First, create the following file structure:

```text
app
├── components
│   └── payments
│       ├── columns.gts
│       ├── data-table-features.ts
│       └── data-table.gts
└── templates
    └── payments.gts
```

- `columns.gts` contains the column definitions and the components that their cells render.
- `data-table-features.ts` contains the shared `features` object that tells TanStack Table which
  behavior to enable.
- `data-table.gts` contains the `<DataTable />` component.
- `templates/payments.gts` renders the table, with the data that its route loads.

### Set up Table Features

TanStack Table v9 is feature-based. You opt into each behavior that you want (for example sorting,
filtering and pagination) with `tableFeatures()`. Tree shaking removes anything that you do not list
from your bundle. That includes the built-in filter and sort functions. Register the functions that
your columns use under `filterFns` and `sortFns`. In this guide, the email filter uses
`includesString`, and string columns sort with `text` / `alphanumeric`.

```ts
// app/components/payments/data-table-features.ts
import {
  columnFilteringFeature,
  columnVisibilityFeature,
  createFilteredRowModel,
  createPaginatedRowModel,
  createSortedRowModel,
  filterFn_includesString,
  rowPaginationFeature,
  rowSelectionFeature,
  rowSortingFeature,
  sortFn_alphanumeric,
  sortFn_text,
  tableFeatures,
} from '@ember-joinery/data-table'

// New in v9: declare the features this table uses — anything you don't
// register is tree-shaken out of the bundle.
export const features = tableFeatures({
  columnFilteringFeature,
  columnVisibilityFeature,
  rowPaginationFeature,
  rowSelectionFeature,
  rowSortingFeature,
  filteredRowModel: createFilteredRowModel(),
  paginatedRowModel: createPaginatedRowModel(),
  sortedRowModel: createSortedRowModel(),
  filterFns: { includesString: filterFn_includesString },
  sortFns: { alphanumeric: sortFn_alphanumeric, text: sortFn_text },
})

// Pass this as the first generic argument to `ColumnDef`, `Column`, `Table`,
// and `Row` so each type knows which feature APIs are available.
export type DataTableFeatures = typeof features
```

> **Note:** The table always includes the core row model, so you never register it yourself. For an
> optional feature, create its row model with `create*RowModel()`. Register that row model on the
> features object. There are no more `get*RowModel` table options.

### Basic Table

Start with a basic table.

#### Column Definitions

First, define the columns.

```ts
// app/components/payments/columns.gts
import { createColumnHelper } from '@ember-joinery/data-table'
import { type DataTableFeatures } from './data-table-features'

// This type is used to define the shape of our data.
export type Payment = {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
}

// Use `accessor` for data columns and `display` for columns without one.
const columnHelper = createColumnHelper<DataTableFeatures, Payment>()

export const columns = columnHelper.columns([
  columnHelper.accessor('status', {
    header: 'Status',
  }),
  columnHelper.accessor('email', {
    header: 'Email',
  }),
  columnHelper.accessor('amount', {
    header: 'Amount',
  }),
])
```

> **Note:** Columns define the core of what your table looks like. They define the data that the
> table shows, and how the table formats, sorts and filters it.

#### `<DataTable />` component

Next, create a `<DataTable />` component to render the table. `createTable()` makes the table. With
a function, it reads the options again when a value that the function reads changes (here, `@data`).

```gts
// app/components/payments/data-table.gts
import Component from '@glimmer/component'
import { Table } from '@ember-joinery/ember'
import {
  DataTable as Root,
  createTable,
  type ColumnDef,
  type RowData,
} from '@ember-joinery/data-table'
import { features, type DataTableFeatures } from './data-table-features'

interface DataTableSignature<TData extends RowData> {
  Args: {
    columns: ColumnDef<DataTableFeatures, TData>[]
    data: TData[]
  }
}

export default class DataTable<TData extends RowData> extends Component<DataTableSignature<TData>> {
  table = createTable(() => ({
    features,
    data: this.args.data,
    columns: this.args.columns,
  }))

  <template>
    <Root @table={{this.table}} class="overflow-hidden rounded-md border" as |dt|>
      <Table as |t|>
        <t.Header>
          {{#each (this.table.getHeaderGroups) key="id" as |headerGroup|}}
            <t.Row>
              {{#each headerGroup.headers key="id" as |header|}}
                <t.Head {{dt.head header}}>
                  {{#unless header.isPlaceholder}}
                    <this.table.FlexRender @header={{header}} />
                  {{/unless}}
                </t.Head>
              {{/each}}
            </t.Row>
          {{/each}}
        </t.Header>
        <t.Body>
          {{#let (this.table.getRowModel) as |rowModel|}}
            {{#each rowModel.rows key="id" as |row|}}
              <t.Row data-state={{if (row.getIsSelected) "selected"}} {{dt.row row}}>
                {{#each (row.getVisibleCells) key="id" as |cell|}}
                  <t.Cell><this.table.FlexRender @cell={{cell}} /></t.Cell>
                {{/each}}
              </t.Row>
            {{else}}
              <t.Row>
                <t.Cell colspan={{@columns.length}} class="h-24 text-center">
                  No results.
                </t.Cell>
              </t.Row>
            {{/each}}
          {{/let}}
        </t.Body>
      </Table>
    </Root>
  </template>
}
```

> **Tip:** If you use `<DataTable />` in multiple places, you can make it reusable. Extract it to
> `app/components/data-table.gts`.
>
> `<DataTable @columns={{columns}} @data={{data}} />`

> **`<this.table.FlexRender />` vs `<FlexRender />`:** Every table that `createTable()` makes has
> `FlexRender` (`<this.table.FlexRender @header={{header}} />`, `@cell={{cell}}`), as v9's tables
> do. So a template that has the table needs no import of its own. The package also exports the same
> component as `FlexRender`, for a template that renders outside the one that owns `table`.

Templates call the table's methods as helpers (`(this.table.getHeaderGroups)`). They also call the
methods of its rows, cells, columns and headers (`(row.getIsSelected)`, `(row.getVisibleCells)`).
`createTable()` binds each method to its own object. A template needs this, because it calls a
function without the object that the function came from. `dt.head` and `dt.row` mark the header
cells and rows for `DataTableHarness`. `dt.head` also gives each header cell its sort, in
`aria-sort`.

#### Render the table

Finally, render the table in the page template.

```gts
// app/templates/payments.gts
import DataTable from 'my-app/components/payments/data-table'
import { columns } from 'my-app/components/payments/columns'

<template>
  <div class="container mx-auto py-10">
    <DataTable @columns={{columns}} @data={{@model}} />
  </div>
</template>
```

### Cell Formatting

Format the amount cell to show the dollar amount. Also align the cell to the right.

#### Update columns definition

Update the `header` and `cell` definitions for amount as follows. A column's `header` or `cell` can
be a string, a function of its context, or a component. `flexComponent(Component)` passes the
context's members to the component as arguments (`@row`, `@column`, `@table`, `@getValue`…).

```gts
import { flexComponent, type CellComponentSignature } from '@ember-joinery/data-table'
import type { TOC } from '@ember/component/template-only'

const formatted = (amount: unknown) =>
  new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
  }).format(parseFloat(String(amount)))

const AmountHeader = <template>
  <div class="text-right">Amount</div>
</template>

const AmountCell: TOC<CellComponentSignature<DataTableFeatures, Payment>> = <template>
  <div class="text-right font-medium">{{formatted (@row.getValue "amount")}}</div>
</template>

export const columns = columnHelper.columns([
  columnHelper.accessor('amount', {
    header: flexComponent(AmountHeader),
    cell: flexComponent(AmountCell),
  }),
])
```

You can use the same approach to format other cells and headers.

### Row Actions

Add row actions to the table, with a `<DropdownMenu />` component.

#### Update columns definition

Update the columns definition to add a new `actions` column. The `actions` cell renders a
`<DropdownMenu />` component.

```gts
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { MoreHorizontal } from 'lucide'
import { Button, DropdownMenu, Icon } from '@ember-joinery/ember'

const copyPaymentId = (payment: Payment) => navigator.clipboard.writeText(payment.id)

const Actions: TOC<CellComponentSignature<DataTableFeatures, Payment>> = <template>
  {{#let @row.original as |payment|}}
    <DropdownMenu as |m|>
      <Button @variant="ghost" class="h-8 w-8 p-0" {{m.trigger}}>
        <span class="sr-only">Open menu</span>
        <Icon @icon={{MoreHorizontal}} class="h-4 w-4" />
      </Button>
      <m.Content @align="end">
        <m.Label>Actions</m.Label>
        <m.Item {{on "click" (fn copyPaymentId payment)}}>Copy payment ID</m.Item>
        <m.Separator />
        <m.Item>View customer</m.Item>
        <m.Item>View payment details</m.Item>
      </m.Content>
    </DropdownMenu>
  {{/let}}
</template>

export const columns = columnHelper.columns([
  // ...
  columnHelper.display({
    id: 'actions',
    cell: flexComponent(Actions),
  }),
  // ...
])
```

You can get the row data from `@row.original` in the cell's component. Use it to handle actions for
your row. For example, use the `id` to make a DELETE call to your API.

### Pagination

Next, add pagination to the table.

#### Pagination is already enabled

The features object includes `rowPaginationFeature` and `createPaginatedRowModel()`. So the table
automatically paginates rows into pages of 10, and you add nothing to `createTable()`. To customize
the page size or implement manual pagination, see the
[pagination docs](https://tanstack.com/table/latest/docs/guide/pagination).

#### Add pagination controls

Add pagination controls to the table with the `<Button />` component and the `table.previousPage()`,
`table.nextPage()` API methods. `dt.previousPage` and `dt.nextPage` mark them for the harness.

```gts
import { on } from '@ember/modifier'
import { Button } from '@ember-joinery/ember'

const not = (value: boolean) => !value

<template>
  <Root @table={{this.table}} as |dt|>
    <div class="overflow-hidden rounded-md border">
      <Table as |t|>{{! ... }}</Table>
    </div>
    <div class="flex items-center justify-end space-x-2 py-4">
      <Button
        @variant="outline"
        @size="sm"
        disabled={{not (this.table.getCanPreviousPage)}}
        {{on "click" this.table.previousPage}}
        {{dt.previousPage}}
      >
        Previous
      </Button>
      <Button
        @variant="outline"
        @size="sm"
        disabled={{not (this.table.getCanNextPage)}}
        {{on "click" this.table.nextPage}}
        {{dt.nextPage}}
      >
        Next
      </Button>
    </div>
  </Root>
</template>
```

For a more advanced pagination component, see [Reusable Components](#reusable-components).

### Sorting

Make the email column sortable.

The features object already has the `rowSortingFeature` and the sorted row model. So the only
remaining step is to connect the sorting state.

#### Update `<DataTable>`

The table keeps its own tracked state, so this step is optional in Ember. A template that reads the
table re-renders when its sorting changes. To own the state yourself, as upstream does with
`React.useState`, keep it in a `tableState()`. Then pass its `value` and `set`:

```gts
import { createTable, tableState, type SortingState } from '@ember-joinery/data-table'

export default class DataTable<TData extends RowData> extends Component<DataTableSignature<TData>> {
  sorting = tableState<SortingState>([])

  table = createTable(() => ({
    features,
    data: this.args.data,
    columns: this.args.columns,
    onSortingChange: this.sorting.set,
    state: {
      sorting: this.sorting.value,
    },
  }))

  // ...
}
```

#### Make header cell sortable

Now update the `email` header cell to add sorting controls.

```gts
import { ArrowUpDown } from 'lucide'
import type { HeaderComponentSignature, Column } from '@ember-joinery/data-table'

const toggleSorting = (column: Column<DataTableFeatures, Payment>) =>
  column.toggleSorting(column.getIsSorted() === 'asc')

const EmailHeader: TOC<HeaderComponentSignature<DataTableFeatures, Payment>> = <template>
  <Button @variant="ghost" {{on "click" (fn toggleSorting @column)}}>
    Email
    <Icon @icon={{ArrowUpDown}} class="ml-2 h-4 w-4" />
  </Button>
</template>

export const columns = columnHelper.columns([
  columnHelper.accessor('email', {
    header: flexComponent(EmailHeader),
  }),
])
```

When the user toggles the header cell, the table sorts automatically (asc and desc). `dt.head` puts
the column's sort on its header cell, in `aria-sort`.

### Filtering

Add a search input to filter the emails in the table.

The features object already has the `columnFilteringFeature` and the filtered row model. So the only
steps are to connect the filter state and to render an input.

#### Update `<DataTable>`

```gts
import { Input } from '@ember-joinery/ember'
import { type ColumnFiltersState } from '@ember-joinery/data-table'

export default class DataTable<TData extends RowData> extends Component<DataTableSignature<TData>> {
  sorting = tableState<SortingState>([])
  columnFilters = tableState<ColumnFiltersState>([])

  table = createTable(() => ({
    features,
    data: this.args.data,
    columns: this.args.columns,
    onSortingChange: this.sorting.set,
    onColumnFiltersChange: this.columnFilters.set,
    state: {
      sorting: this.sorting.value,
      columnFilters: this.columnFilters.value,
    },
  }))

  get emailFilter(): string {
    return (this.table.getColumn('email')?.getFilterValue() as string) ?? ''
  }

  filterEmails = (value: string) => this.table.getColumn('email')?.setFilterValue(value)

  <template>
    <Root @table={{this.table}} as |dt|>
      <div class="flex items-center py-4">
        <Input
          placeholder="Filter emails..."
          @value={{this.emailFilter}}
          @onValueChange={{this.filterEmails}}
          class="max-w-sm"
          {{dt.filter "email"}}
        />
      </div>
      <div class="overflow-hidden rounded-md border">
        <Table as |t|>{{! ... }}</Table>
      </div>
    </Root>
  </template>
}
```

The `email` column now has a filter. You can add filters to other columns too. To customize filters,
see the [filtering docs](https://tanstack.com/table/latest/docs/guide/column-filtering). When a
filter changes the rows, the table goes back to the first page, as TanStack's does. It goes back
after the render that saw the change.

### Visibility

Use TanStack Table's visibility API to add column visibility.

#### Update `<DataTable>`

```gts
import { DropdownMenu } from '@ember-joinery/ember'
import { type ColumnVisibilityState } from '@ember-joinery/data-table'

export default class DataTable<TData extends RowData> extends Component<DataTableSignature<TData>> {
  // ...
  columnVisibility = tableState<ColumnVisibilityState>({})

  table = createTable(() => ({
    // ...
    onColumnVisibilityChange: this.columnVisibility.set,
    state: {
      // ...
      columnVisibility: this.columnVisibility.value,
    },
  }))

  get hideableColumns() {
    return this.table.getAllColumns().filter(column => column.getCanHide())
  }

  <template>
    <Root @table={{this.table}} as |dt|>
      <div class="flex items-center py-4">
        <Input
          placeholder="Filter emails..."
          {{! ... }}
        />
        <DropdownMenu {{dt.viewOptions}} as |m|>
          <Button @variant="outline" class="ml-auto" {{m.trigger}}>Columns</Button>
          <m.Content @align="end">
            {{#each this.hideableColumns key="id" as |column|}}
              <m.CheckboxItem
                class="capitalize"
                @checked={{(column.getIsVisible)}}
                @onCheckedChange={{column.toggleVisibility}}
              >
                {{column.id}}
              </m.CheckboxItem>
            {{/each}}
          </m.Content>
        </DropdownMenu>
      </div>
      <div class="overflow-hidden rounded-md border">
        <Table as |t|>{{! ... }}</Table>
      </div>
    </Root>
  </template>
}
```

This adds a dropdown menu that you can use to toggle column visibility.

### Row Selection

Next, add row selection to the table.

#### Update column definitions

```gts
import { Checkbox } from '@ember-joinery/ember'
import type { CheckedState } from '@ember-joinery/primitives/checkbox'
import type { Row, Table } from '@ember-joinery/data-table'

const pageSelection = (table: Table<DataTableFeatures, Payment>): CheckedState =>
  table.getIsAllPageRowsSelected() || (table.getIsSomePageRowsSelected() && 'indeterminate')
const toggleAllPageRows = (table: Table<DataTableFeatures, Payment>, value: CheckedState) =>
  table.toggleAllPageRowsSelected(!!value)
const toggleRow = (row: Row<DataTableFeatures, Payment>, value: CheckedState) =>
  row.toggleSelected(!!value)

const SelectAll: TOC<HeaderComponentSignature<DataTableFeatures, Payment>> = <template>
  <Checkbox
    @checked={{pageSelection @table}}
    @onCheckedChange={{fn toggleAllPageRows @table}}
    aria-label="Select all"
  />
</template>

const SelectRow: TOC<CellComponentSignature<DataTableFeatures, Payment>> = <template>
  <Checkbox
    @checked={{(@row.getIsSelected)}}
    @onCheckedChange={{fn toggleRow @row}}
    aria-label="Select row"
  />
</template>

export const columns = columnHelper.columns([
  columnHelper.display({
    id: 'select',
    header: flexComponent(SelectAll),
    cell: flexComponent(SelectRow),
    enableSorting: false,
    enableHiding: false,
  }),
])
```

#### Update `<DataTable>`

```ts
import { type RowSelectionState } from '@ember-joinery/data-table'

export default class DataTable<TData extends RowData> extends Component<DataTableSignature<TData>> {
  sorting = tableState<SortingState>([])
  columnFilters = tableState<ColumnFiltersState>([])
  columnVisibility = tableState<ColumnVisibilityState>({})
  rowSelection = tableState<RowSelectionState>({})

  table = createTable(() => ({
    features,
    data: this.args.data,
    columns: this.args.columns,
    onSortingChange: this.sorting.set,
    onColumnFiltersChange: this.columnFilters.set,
    onColumnVisibilityChange: this.columnVisibility.set,
    onRowSelectionChange: this.rowSelection.set,
    state: {
      sorting: this.sorting.value,
      columnFilters: this.columnFilters.value,
      columnVisibility: this.columnVisibility.value,
      rowSelection: this.rowSelection.value,
    },
  }))
}
```

This adds a checkbox to each row and a checkbox in the header to select all rows.

#### Show selected rows

You can show the number of selected rows using the `table.getFilteredSelectedRowModel()` API.

```gts
<div class="flex-1 text-sm text-muted-foreground">
  {{#let
    (this.table.getFilteredSelectedRowModel) (this.table.getFilteredRowModel)
    as |selected filtered|
  }}
    {{selected.rows.length}} of {{filtered.rows.length}} row(s) selected.
  {{/let}}
</div>
```

### Reusable Components

Here are some components that you can use to build your data tables. Upstream's components come from
its [Tasks](https://ui.shadcn.com/examples/tasks) demo. These are their Ember ports. Each takes the
table, or a column, as an argument.

#### Column header

Make any column header sortable and hideable.

```gts
// app/components/data-table-column-header.gts
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { ArrowDown, ArrowUp, ChevronsUpDown, EyeOff } from 'lucide'
import { Button, DropdownMenu, Icon } from '@ember-joinery/ember'
import type { Column } from '@ember-joinery/data-table'

const iconFor = (sorted: false | 'asc' | 'desc') =>
  sorted === 'desc' ? ArrowDown : sorted === 'asc' ? ArrowUp : ChevronsUpDown
const sort = (column: Column<DataTableFeatures, unknown>, desc: boolean) =>
  column.toggleSorting(desc)
const hide = (column: Column<DataTableFeatures, unknown>) => column.toggleVisibility(false)

<template>
  {{#if (@column.getCanSort)}}
    <div class="flex items-center gap-2" ...attributes>
      <DropdownMenu as |m|>
        <Button
          @variant="ghost"
          @size="sm"
          class="-ml-3 h-8 data-[state=open]:bg-accent"
          {{m.trigger}}
        >
          <span>{{@title}}</span>
          <Icon @icon={{iconFor (@column.getIsSorted)}} />
        </Button>
        <m.Content @align="start">
          <m.Item {{on "click" (fn sort @column false)}}><Icon @icon={{ArrowUp}} />Asc</m.Item>
          <m.Item {{on "click" (fn sort @column true)}}><Icon @icon={{ArrowDown}} />Desc</m.Item>
          <m.Separator />
          <m.Item {{on "click" (fn hide @column)}}><Icon @icon={{EyeOff}} />Hide</m.Item>
        </m.Content>
      </DropdownMenu>
    </div>
  {{else}}
    <div ...attributes>{{@title}}</div>
  {{/if}}
</template>
```

```gts
const EmailHeader = <template>
  <DataTableColumnHeader @column={{@column}} @title="Email" />
</template>

export const columns = columnHelper.columns([
  columnHelper.accessor('email', {
    header: flexComponent(EmailHeader),
  }),
])
```

#### Pagination

Add pagination controls to your table including page size and selection count.

```gts
// app/components/data-table-pagination.gts
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { ChevronLeft, ChevronRight, ChevronsLeft, ChevronsRight } from 'lucide'
import { Button, Icon, Select } from '@ember-joinery/ember'

const PAGE_SIZES = ['10', '20', '25', '30', '40', '50']
const not = (value: boolean) => !value
const plusOne = (value: number) => value + 1
const minusOne = (value: number) => value - 1
const setPageSize = (table: Table<DataTableFeatures, unknown>, value: string) =>
  table.setPageSize(Number(value))

<template>
  <div class="flex items-center justify-between px-2">
    <div class="flex-1 text-sm text-muted-foreground">
      {{#let (@table.getFilteredSelectedRowModel) (@table.getFilteredRowModel) as |s f|}}
        {{s.rows.length}}
        of
        {{f.rows.length}}
        row(s) selected.
      {{/let}}
    </div>
    <div class="flex items-center space-x-6 lg:space-x-8">
      <div class="flex items-center space-x-2">
        <p class="text-sm font-medium">Rows per page</p>
        <Select
          @value="{{@table.state.pagination.pageSize}}"
          @onValueChange={{fn setPageSize @table}}
          as |s|
        >
          <s.Trigger class="h-8 w-[70px]" aria-label="Rows per page"><s.Value /></s.Trigger>
          <s.Content @side="top">
            {{#each PAGE_SIZES as |pageSize|}}
              <s.Item @value={{pageSize}}>{{pageSize}}</s.Item>
            {{/each}}
          </s.Content>
        </Select>
      </div>
      <div class="flex w-[100px] items-center justify-center text-sm font-medium">
        Page
        {{plusOne @table.state.pagination.pageIndex}}
        of
        {{(@table.getPageCount)}}
      </div>
      <div class="flex items-center space-x-2">
        <Button
          @variant="outline"
          @size="icon"
          class="hidden size-8 lg:flex"
          disabled={{not (@table.getCanPreviousPage)}}
          {{on "click" (fn @table.setPageIndex 0)}}
        >
          <span class="sr-only">Go to first page</span>
          <Icon @icon={{ChevronsLeft}} />
        </Button>
        <Button
          @variant="outline"
          @size="icon"
          class="size-8"
          disabled={{not (@table.getCanPreviousPage)}}
          {{on "click" @table.previousPage}}
        >
          <span class="sr-only">Go to previous page</span>
          <Icon @icon={{ChevronLeft}} />
        </Button>
        <Button
          @variant="outline"
          @size="icon"
          class="size-8"
          disabled={{not (@table.getCanNextPage)}}
          {{on "click" @table.nextPage}}
        >
          <span class="sr-only">Go to next page</span>
          <Icon @icon={{ChevronRight}} />
        </Button>
        <Button
          @variant="outline"
          @size="icon"
          class="hidden size-8 lg:flex"
          disabled={{not (@table.getCanNextPage)}}
          {{on "click" (fn @table.setPageIndex (minusOne (@table.getPageCount)))}}
        >
          <span class="sr-only">Go to last page</span>
          <Icon @icon={{ChevronsRight}} />
        </Button>
      </div>
    </div>
  </div>
</template>
```

```gts
<DataTablePagination @table={{this.table}} />
```

#### Column toggle

A component to toggle column visibility.

```gts
// app/components/data-table-view-options.gts
import { Settings2 } from 'lucide'
import { Button, DropdownMenu, Icon } from '@ember-joinery/ember'

const toggleable = (table: Table<DataTableFeatures, unknown>) =>
  table
    .getAllColumns()
    .filter(column => typeof column.accessorFn !== 'undefined' && column.getCanHide())

<template>
  <DropdownMenu as |m|>
    <Button @variant="outline" @size="sm" class="ml-auto hidden h-8 lg:flex" {{m.trigger}}>
      <Icon @icon={{Settings2}} />
      View
    </Button>
    <m.Content @align="end" class="w-[150px]">
      <m.Label>Toggle columns</m.Label>
      <m.Separator />
      {{#each (toggleable @table) key="id" as |column|}}
        <m.CheckboxItem
          class="capitalize"
          @checked={{(column.getIsVisible)}}
          @onCheckedChange={{column.toggleVisibility}}
        >
          {{column.id}}
        </m.CheckboxItem>
      {{/each}}
    </m.Content>
  </DropdownMenu>
</template>
```

```gts
<DataTableViewOptions @table={{this.table}} />
```

These three are recipes, as upstream's are. They are not in the package. Copy them into your app.
Change them as you like. Give the pagination's buttons `{{dt.previousPage}}` and `{{dt.nextPage}}`,
and give the view options' menu `{{dt.viewOptions}}`. Then `DataTableHarness` can find them.

## In a grid

This section is Joinery's own, not upstream's. Give a `DataTable` a `@table`, a `@label` and no
block. It then renders its table in [Lattice](https://ember-workbench.dev/lattice/)'s `LatticeGrid`:
a virtual `role="grid"` with the APG grid keyboard. Only the rows in view are in the DOM. The
table is the same `createTable()` table, on the same engine, so its features, state and options
stay the same.

<Example @name="data-table-grid" @title="In a grid" @align="start" />

1. Add the styles of the grid. They use Joinery's tokens, in a `lattice` layer after Joinery's:

   ```bash
   pnpm add @ember-lattice/theme
   ```

   ```css
   @import '@ember-lattice/theme/lattice.css';
   ```

2. Give the grid a parent with a height. The grid shows only the rows that fit.

3. Render the table without a block:

   ```gts
   <div class="h-64">
     <DataTable @table={{this.table}} @label="Payments" />
   </div>
   ```

The grid reads the Lattice options of its columns, in `meta.lattice`, not their `cell`:

| Option                | What it does                                                           |
| --------------------- | ---------------------------------------------------------------------- |
| `meta.lattice.format` | A function of the value that gives the text of the cell (`$316.00`)    |
| `meta.lattice.cell`   | A component for the cell. It gets `@cell`, `@row`, `@value` and more   |
| `meta.lattice.align`  | `start`, `end` or `center`                                             |
| `header`              | A string, or a function that gives one. The grid renders no component  |
| `selectionColumn()`   | From `@ember-lattice/ember`: the column of checkboxes                  |
| `columnSizingFeature` | Gives each column its `size`. Add `columnResizingFeature` to resize it |

Test it with `GridHarness` from `@ember-lattice/test-support`, not with `DataTableHarness` (see
[Testing](#testing)). Lattice adds more to a grid than a data table has: row models for data on a
server, editing, pinning, grouping and saved state. Its guide shows them.

## API Reference

### `DataTable`

| Argument         | Type                              | Default           | What it is                                                                                |
| ---------------- | --------------------------------- | ----------------- | ----------------------------------------------------------------------------------------- |
| `@data`          | `TData[]`                         |                   | The template form: the rows. The table comes from the declarations of the block           |
| `@table`         | `Table`                           |                   | The upstream shape: the table, from `createTable()`. You write the table in the block     |
| `@getRowId`      | `(row, index, parent?) => string` | the row's index   | With `@data`: the id of a row, for its selection and the harness                          |
| `@initialState`  | `Partial<TableState>`             |                   | With `@data`: the state at the start. It is read one time                                 |
| `@state`         | `Partial<TableState>`             |                   | With `@data`: the slices of the state that you own                                        |
| `@onStateChange` | `(state: TableState) => void`     |                   | With `@data`: called with the whole state after each change                               |
| `@features`      | `TableFeatures`                   | `defaultFeatures` | With `@data`: the features of the table, from `tableFeatures()`. It is read one time      |
| `@tableClass`    | `string`                          |                   | With `@data`: the classes of an element around the table. Without it, there is no element |
| `@name`          | `string`                          |                   | Its name, for `DataTableHarness`                                                          |
| `@as`            | `TagName`                         | `div`             | The tag to render                                                                         |
| `@label`         | `string`                          |                   | With `@table` and no block: the name of the grid. It is necessary there                   |
| `@rowHeight`     | `number`                          | the theme's       | With `@table` and no block: the height of a row of the grid, in px                        |

With `@data`, it renders the toolbar, the table and the footer. With `@table`, it renders an element
of its own, with no style, around what you put in its block. With `@table` and no block, it renders
the table in a `LatticeGrid` (see [In a grid](#in-a-grid)). In the forms with a block, it yields:

| Yield               | Goes on                          | What it does                                                                                          |
| ------------------- | -------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `t.Column`          |                                  | With `@data`: declares a column (see [Columns](#columns))                                             |
| `t.SelectionColumn` |                                  | With `@data`: declares the selection column (see [Select rows](#select-rows))                         |
| `dt.table`          |                                  | The table: the one that it was given, or the one that it makes from `@data`                           |
| `dt.FlexRender`     |                                  | `FlexRender`                                                                                          |
| `dt.head header`    | each header cell (`t.Head`)      | Its sort in `aria-sort` (on the column sorted first), `colspan` over grouped columns, the column's id |
| `dt.row row`        | each body row (`t.Row`)          | The row's id                                                                                          |
| `dt.filter id`      | a filter input                   | The column it filters                                                                                 |
| `dt.previousPage`   | the previous page button         | Marks it                                                                                              |
| `dt.nextPage`       | the next page button             | Marks it                                                                                              |
| `dt.viewOptions`    | the column menu (`DropdownMenu`) | Marks it                                                                                              |

Each modifier marks its element for `DataTableHarness`. Only `dt.head` does more: it also adds ARIA.
With `@data`, the table puts `dt.head` and `dt.row` on its own header cells and rows.

The blocks are `<:columns>`, `<:toolbar>`, `<:footer>`, `<:empty>` and `<:bodyEnd>` (see
[The blocks around the table](#the-blocks-around-the-table)), and the default block.

### `t.Column` and `t.SelectionColumn`

[Columns](#columns), [Cells and headers](#cells-and-headers) and [Select rows](#select-rows) give
their arguments and their blocks. `DataTableColumnArgs`, `DataTableCellContext` and
`DataTableHeaderContext` are their types.

### `defaultFeatures`

The features of a `<DataTable @data>` that gets no `@features`: the features of upstream's example.
These are sorting, column filters, pagination, column visibility and row selection, with their row
models, the `includesString` filter, and the `text` and `alphanumeric` sorts. `DefaultFeatures` is
its type.

### `createTable(options)`

Makes a TanStack table that Ember tracks, as upstream's `useTable` does in React. It is the Lattice
engine's `constructTable()` with reactivity bindings on Ember's autotracking (`emberReactivity()`). A
template or getter can read the table: a row model, a column's sort or `table.state`. It re-renders
when the values that it read change, and nothing else re-renders.

| Argument  | Type                                   | What it is                                                                                                                |
| --------- | -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `options` | `TableOptions` or `() => TableOptions` | table-core's options. Given a function, it reads them again when what the function read changes. It reads `features` once |

It returns table-core's table (`EmberTable<TFeatures, TData>`), with:

| Member          | What it is                                                                            |
| --------------- | ------------------------------------------------------------------------------------- |
| `FlexRender`    | `FlexRender`, so a template with the table needs no import: `<this.table.FlexRender>` |
| `state`         | The table's whole state (`table.store.state`), tracked                                |
| `setOptions()`  | table-core's: what it changes stays on top of what the options function gives         |
| everything else | table-core's API; row, cell, column and header methods come bound to their object     |

Without `state`, the table keeps its own (from `initialState`, and its `reset*()` go back to
it). With a slice in `state` and its `on<Slice>Change`, you own that slice.

### `emberReactivity()`

TanStack Table v9 leaves reactivity to its adapters, through a table's `coreReactivityFeature`.
`emberReactivity()` is Ember's adapter: it keeps the table's state in tracked atoms. It computes a
derived value where code reads it, so autotracking follows it. It runs the resets that table-core
puts off until after a render, and `settled()` waits for them. `createTable()` uses it. For a table
without the rest, pass it yourself to the engine's `constructTable()`:

```ts
import { constructTable, emberReactivity, tableFeatures } from '@ember-joinery/data-table'

const features = tableFeatures({
  coreReactivityFeature: emberReactivity(),
  rowSortingFeature,
  sortedRowModel: createSortedRowModel(),
})

const table = constructTable({ features, data, columns })
```

Such a table reads plain options, so it does not follow changes to them. Its rows' methods are not
bound for templates.

### `tableState(initial)`

A tracked slice of table state that you own (upstream's `React.useState` for a table). `value` is
the slice. `set` takes a value or an updater, because `on<Slice>Change` can give it either. `set` is
bound, so pass it as it is: `onSortingChange: this.sorting.set`.

### `FlexRender`

| Argument  | Type     | What it renders                                                    |
| --------- | -------- | ------------------------------------------------------------------ |
| `@header` | `Header` | Its column's `header`, with the header's context                   |
| `@cell`   | `Cell`   | Its column's `cell` (or `aggregatedCell`), with the cell's context |
| `@footer` | `Header` | Its column's `footer`, with the header's context                   |

A column's template can be a string, a function of the context, or a component. From a function, a
string or number renders as text, and `null`, `undefined` and booleans render as nothing. A
component gets `@context` and each of its members. These are `@table`, `@column`, `@header` for a
header, and `@row`, `@cell`, `@getValue`, `@renderValue` for a cell. `flexComponent(Component)` puts
a component in a column definition (table-core's types take strings and functions there). Type the
component with `CellComponentSignature<TFeatures, TData, TValue?>` or `HeaderComponentSignature<…>`.

### Data attributes

| Element                  | Attribute            | Value                                                                           |
| ------------------------ | -------------------- | ------------------------------------------------------------------------------- |
| `DataTable`              | `data-test-jn`       | `data-table`                                                                    |
|                          | `data-test-jn-name`  | its `@name`                                                                     |
|                          | `id`                 | its own, unless you give one                                                    |
| each part                | `data-test-jn-part`  | `head`, `row`, `filter`, `previous-page`, `next-page` or `view-options`         |
|                          | `data-test-jn-value` | the column's id (`head`, `filter`) or the row's (`row`)                         |
|                          | `data-test-jn-owner` | the `DataTable`'s `id`                                                          |
| a header cell            | `aria-sort`          | `ascending` or `descending`, on the column sorted first                         |
| a selected row           | `data-state`         | `selected`. With `@table`, you set it (`{{if (row.getIsSelected) "selected"}}`) |
| a header cell, a cell    | `data-align`         | the `@align` of its column, with `@data`                                        |
| the last row of the body | `data-slot`          | `data-table-body-end`: the row of `<:bodyEnd>`, with `@data`                    |

## Keyboard interactions

A data table is a table, not a grid. The keyboard reaches its controls, and each control is a native
one. A data table in a grid (`@table`, `@label` and no block) has one tab stop, and the arrow keys
move between its cells. [Lattice's guide](https://ember-workbench.dev/lattice/) gives the keys.

| Key              | What it does                                                                                                                       |
| ---------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `Tab`            | Moves through the filter, the column menu, the header's buttons and checkboxes, each row's, and the page buttons, in reading order |
| `Space`          | On a checkbox, selects or deselects its row (or, in the header, the page)                                                          |
| `Enter`, `Space` | On a sort button, sorts by its column; on a page button, turns the page                                                            |
| `ArrowDown`, …   | In the column menu, as in every Dropdown Menu                                                                                      |

Rows keep their elements as they sort and filter, because each row has its id as its key. So focus
stays on a row's checkbox or a sort button that re-renders.

## Accessibility

- A sortable column's header cell gives its sort order in `aria-sort`, as the
  [APG's sortable table](https://www.w3.org/WAI/ARIA/apg/patterns/table/examples/sortable-table/)
  does. Upstream's header cells say nothing, and a screen reader hears only the sort button's name.
  The attribute goes on the column sorted first, because ARIA asks for one at a time. With `@data`,
  the table adds it. With `@table`, `dt.head` adds it.
- The checkboxes have names (`Select all`, `Select row`). The header's checkbox is `mixed` while
  some rows of the page are selected.
- Upstream's actions column has no header. The examples give it a visually hidden one (`Actions`,
  from a `<:header>` block), because every header cell needs a name (axe's `empty-table-header`).
  Its hidden text, `Open menu`, names its trigger.
- The placeholder names the filter, as in upstream. A visible label names it better.

## Testing

`DataTableHarness` from `@ember-joinery/data-table/test-support` drives the parts inside a
`DataTable`, in both forms. It reads the rows and columns that show, and each column's sort (from `aria-sort`). It
also reads the selected rows (from their checkboxes). It uses the table as a user does:

```ts
import { DataTableHarness } from '@ember-joinery/data-table/test-support'

const payments = new DataTableHarness('payments') // <DataTable @name="payments">
await payments.filter('ken')
await payments.read('column', 'email').should.eql(['ken99@example.com'])
await payments.sort('email')
await payments.read('sortOf', 'email').should.equal('ascending')
await payments.toggleRow(0)
await payments.read('selectedRows').should.eql([0])
await payments.toggleColumn('status')
await payments.read('isColumnShown', 'status').should.be.false()
```

A column is its id, its header's text, or its position among those shown.

| Member                                      | What it is                                                          |
| ------------------------------------------- | ------------------------------------------------------------------- |
| `table`                                     | The `TableHarness` inside                                           |
| `columns`, `columnIds`, `columnHeads`       | The columns shown: their headers' text, their ids, their cells      |
| `head(column)`, `isColumnShown(id)`         | A column's header cell; whether it is shown                         |
| `rows`, `rowIds`, `rowElements`, `rowCount` | The rows shown (this page): their cells' text, ids, elements, count |
| `row(index)`, `cell(index, column)`         | A row; a row's cell in a column                                     |
| `column(column)`                            | The text of every row's cell in a column                            |
| `isEmpty`, `emptyText`                      | Whether no rows show, and what the body says then (`No results.`)   |
| `sortOf(column)`, `sortedBy`                | `ascending`, `descending` or `none`; the column sorted first        |
| `sortButton(column)`, `sort(column)`        | The button in a column's header, and a click on it                  |
| `filterInput(id?)`, `filterValue(id?)`      | A filter, and what it holds                                         |
| `filter(value, id?)`                        | Types into a filter                                                 |
| `canPreviousPage`, `canNextPage`            | Whether each page button can be used                                |
| `previousPage()`, `nextPage()`              | Clicks a page button                                                |
| `scrollToEnd()`                             | Scrolls the last row into view, again while more rows come in       |
| `rowCheckbox(index)`, `selectAll`           | A row's checkbox, and the header's (`CheckboxHarness`es)            |
| `isSelected(index)`, `selectedRows`         | Whether a row is selected; the selected rows' indexes               |
| `toggleRow(index)`, `toggleAll()`           | Clicks a row's checkbox, or the header's                            |
| `viewOptions`                               | The column menu, a `DropdownMenuHarness`                            |
| `columnOptions()`, `toggleColumn(label)`    | The columns it offers; toggles one                                  |

A `DataTable` with `@table`, a `@label` and no block renders a grid. `GridHarness` from
`@ember-lattice/test-support` drives it. It finds the grid by its `@label`:

```ts
import { ember } from '@harnessed-ts/ember'
import { GridHarness } from '@ember-lattice/test-support'

const grid = GridHarness.named(ember(), 'Payments')
await grid.header('Email').toggleSort()
assert.strictEqual(await grid.header('Email').sort(), 'ascending')
assert.strictEqual(await grid.cell(0, 'email').text(), 'Abe45@example.com')
await grid.toggleRowSelection(0)
```

`settled()` waits for the work that a table puts off until after a render. An example is the return
to the first page when a filter changes the rows. So after each action, the table is in its final
state. Each example's Test tab has a whole test.

## Upstream

shadcn/ui's [Data Table](https://ui.shadcn.com/docs/components/radix/data-table), from
`apps/v4/content/docs/components/radix/data-table.mdx` and its examples at shadcn-ui/ui@8ab2771,
in the Nova style, on [TanStack Table](https://tanstack.com/table) v9's core (9.3.1), which
upstream reaches through `@tanstack/react-table`, in Lattice's port of it, `@ember-lattice/core`.
