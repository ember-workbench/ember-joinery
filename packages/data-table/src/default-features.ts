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
} from '@ember-lattice/core'

/**
 * The features a `<DataTable @data>` uses when it gets no `@features`: the set of upstream's
 * data table demo. These are sorting, column filters, pagination, column visibility and row
 * selection, with their row models, the `includesString` filter and the `text` and
 * `alphanumeric` sorts. Spread it to add a feature:
 *
 *   const features = tableFeatures({ ...defaultFeatures, columnPinningFeature })
 */
export const defaultFeatures = tableFeatures({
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

/** The type of `defaultFeatures`: the features of a `<DataTable @data>` with no `@features`. */
export type DefaultFeatures = typeof defaultFeatures
