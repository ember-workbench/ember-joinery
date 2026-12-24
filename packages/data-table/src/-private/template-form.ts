/*
 * What a `<DataTable @data>` makes from its declarations: the column defs, and the development
 * checks of the declarations.
 */
import { isFunction, isObject } from '@sindresorhus/is'
import type { ColumnDef, RowData, TableFeatures } from '@ember-lattice/core'
import type { Declaration } from './declarations.gts'
import type { DataTableColumnArgs } from './types.ts'

/**
 * The column def of a declaration, as `createColumnHelper()` makes it from the same options:
 * `@id` is `id`, `@field` is `accessorKey` (default `@id`), `@value` is `accessorFn`, `@label`
 * is `header`, `@sortable` and `@hideable` are `enableSorting` and `enableHiding`, `@filter` is
 * `filterFn` and `@size` is `size`. An option that is not given is not in the def, so
 * table-core's default holds. The selection column cannot sort or hide.
 */
export function columnDefOf<TFeatures extends TableFeatures, TData extends RowData>(
  declaration: Declaration,
): ColumnDef<TFeatures, TData> {
  const args = declaration.args
  const def: Record<string, unknown> = { id: declaration.id, header: declaration.label }
  if (declaration.selection) {
    def['enableSorting'] = def['enableHiding'] = false
  } else {
    if (isFunction(args.value)) def['accessorFn'] = args.value
    else def['accessorKey'] = args.field ?? args.id
    if (args.sortable !== undefined) def['enableSorting'] = args.sortable
    if (args.hideable !== undefined) def['enableHiding'] = args.hideable
    if (args.filter !== undefined) def['filterFn'] = args.filter
    if (args.size !== undefined) def['size'] = args.size
  }
  return def as unknown as ColumnDef<TFeatures, TData>
}

/** What a declaration needs from the features, and the argument that needs it. */
const NEEDS: [keyof DataTableColumnArgs<TableFeatures, RowData>, string][] = [
  ['sortable', 'rowSortingFeature'],
  ['filter', 'columnFilteringFeature'],
  ['hideable', 'columnVisibilityFeature'],
]

/** The name of a table in a development message. */
export function titleOf(name: string | undefined): string {
  return name ? `Joinery data table "${name}"` : 'Joinery data table'
}

/**
 * A warning for each declaration that uses a feature that `@features` does not have: a column
 * with `@sortable={{true}}` and no `rowSortingFeature`, a `@filter` with no
 * `columnFilteringFeature`, a `@hideable={{true}}` with no `columnVisibilityFeature`, and a
 * selection column with no `rowSelectionFeature`.
 */
export function missingFeatureWarnings(
  features: object,
  declarations: readonly Declaration[],
  name: string | undefined,
): string[] {
  const table = titleOf(name)
  const has = (feature: string) => feature in features
  const warnings: string[] = []
  for (const declaration of declarations) {
    if (declaration.selection) {
      if (!has('rowSelectionFeature')) {
        warnings.push(
          `${table}: <t.SelectionColumn> needs rowSelectionFeature, but @features does not have it. Add rowSelectionFeature to @features.`,
        )
      }
      continue
    }
    const args = declaration.args
    for (const [arg, feature] of NEEDS) {
      const value = args[arg]
      const used = arg === 'filter' ? value !== undefined : value === true
      if (used && !has(feature)) {
        warnings.push(
          `${table}: the column "${declaration.id}" has @${arg}, but @features does not have ${feature}. Add ${feature} to @features, or remove @${arg}.`,
        )
      }
    }
  }
  return warnings
}

/** The ids that more than one declaration has. */
export function duplicateIds(declarations: readonly Declaration[]): string[] {
  const seen = new Set<string>()
  const duplicates = new Set<string>()
  for (const { id } of declarations) {
    if (seen.has(id)) duplicates.add(id)
    seen.add(id)
  }
  return [...duplicates]
}

const warned = new WeakMap<object, Set<string>>()

/**
 * The development checks of a table's declarations. It throws when two columns have the same
 * id. It logs a warning, once for each table, for each argument whose feature is missing. It
 * uses no `assert` or `warn` of `@ember/debug`: an app can load Ember's production build, where
 * they do nothing. The table calls it only in development (`isDevelopingApp()`).
 */
export function checkDeclarations(
  table: object,
  features: object,
  declarations: readonly Declaration[],
  name: string | undefined,
): void {
  const [duplicate] = duplicateIds(declarations)
  if (duplicate !== undefined) {
    throw new Error(
      `${titleOf(name)}: two columns have the id "${duplicate}". Give each column an @id of its own.`,
    )
  }
  let seen = warned.get(table)
  if (!seen) warned.set(table, (seen = new Set()))
  for (const message of missingFeatureWarnings(features, declarations, name)) {
    if (seen.has(message)) continue
    seen.add(message)
    console.warn(message)
  }
}

/**
 * The state slices of a set of features: what each feature's `getInitialState` gives
 * (`sorting`, `columnFilters`, `pagination`…). Each slice has an `on<Slice>Change` option.
 */
export function stateSlices(features: object): string[] {
  const slices = new Set<string>()
  for (const feature of Object.values(features)) {
    if (!isObject(feature)) continue
    const initial = (feature as { getInitialState?: (state: object) => unknown }).getInitialState
    if (!isFunction(initial)) continue
    const state = initial({})
    if (isObject(state)) for (const key of Object.keys(state)) slices.add(key)
  }
  return [...slices]
}

/** The name of a slice's change option: `sorting` → `onSortingChange`. */
export const changeOption = (slice: string): string =>
  `on${slice.charAt(0).toUpperCase()}${slice.slice(1)}Change`
