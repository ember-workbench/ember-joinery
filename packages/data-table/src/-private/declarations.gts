/*
 * The declarations of a `<DataTable @data>`: `<t.Column>` and `<t.SelectionColumn>`. Their
 * arguments and blocks configure the table.
 *
 * The table yields its block (`<:columns>`, or the default block) more than once, each time
 * with a `t` whose `Column` and `SelectionColumn` are different components:
 *
 * - Register mode, first, in an element outside the page: each declaration adds itself to the
 *   table's `PartRegistry` in its constructor, and renders a marker, so the table knows the
 *   template order of the declarations (a declaration that an `{{#if}}` adds later is
 *   constructed last, but its marker is in its place). The table reads the registry only after
 *   this block.
 * - Header mode, in the header row: each declaration renders its header cell, with its sort
 *   button and its `<:header>` block or its label.
 * - Row mode, in each body row: each declaration renders its cell, with its `<:cell>` block or
 *   the text of its value.
 *
 * Glimmer cannot pass a block as a value, so a block renders where its declaration is: the
 * cells of a row are the declarations of the block, in template order. A hidden column renders
 * no cell. The table owns each cell element: the declaration renders it, not the app.
 */
import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import type Owner from '@ember/owner'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { SafeString } from '@ember/template'
import { ArrowUpDown } from 'lucide'
import Button from '@ember-joinery/ember/components/button'
import Checkbox from '@ember-joinery/ember/components/checkbox'
import Icon from '@ember-joinery/ember/components/icon'
import type { TableParts } from '@ember-joinery/ember/components/table'
import type { CheckedState } from '@ember-joinery/primitives/checkbox'
import { translate } from '@ember-joinery/primitives/i18n'
import type { PartRegistry } from '@ember-joinery/primitives/part-registry'
import { messages } from '../messages.ts'
import { head } from './parts.ts'
import type { DataTableColumnArgs, DataTableSelectionColumnArgs } from './types.ts'

let keys = 0

interface RegisterSignature {
  Args: Partial<DataTableColumnArgs<any, any>> &
    DataTableSelectionColumnArgs & {
      /** @internal The table's registry. */
      registry: PartRegistry<Declaration>
      /** @internal `selection` for `<t.SelectionColumn>`. */
      kind?: 'selection'
    }
  Blocks: { cell: [any]; header: [any] }
}

/** `<t.Column>` and `<t.SelectionColumn>` in register mode: one column of the table. */
export class Declaration extends Component<RegisterSignature> {
  /** A key of its own, on its marker. */
  readonly key = `jn-column-${++keys}`

  constructor(owner: Owner, args: RegisterSignature['Args']) {
    super(owner, args)
    args.registry.add(this)
  }

  /** The selection column: checkboxes, which the table renders. */
  get selection(): boolean {
    return this.args.kind === 'selection'
  }

  get id(): string {
    return this.args.id ?? 'select'
  }

  get label(): string {
    return this.args.label ?? translate(this, messages.selectColumn)
  }

  override willDestroy(): void {
    super.willDestroy()
    this.args.registry.remove(this)
  }

  <template>
    <i data-jn-column={{this.key}}></i>
  </template>
}

/** What a declaration in header mode or row mode reads from its table. */
export interface Renderer {
  /** The header of a column that the table shows, or nothing for a hidden column. */
  headerOf: (id: string | undefined) => any
  /** The cell of a row in a column that the table shows, or nothing. */
  cellOf: (row: any, id: string | undefined) => any
  headerContext: (header: any, label: string | undefined) => unknown
  cellContext: (cell: any) => unknown
  /** The text of a cell with no block. */
  text: (
    cell: any,
    format: ((value: any, row: any) => unknown) | undefined,
  ) => string | number | SafeString | undefined
  widthOf: (size: number | undefined) => SafeString | undefined
  toggleSorting: (column: any) => void
  pageSelection: CheckedState
  toggleAllPageRows: (value: CheckedState) => void
  isRowSelected: (row: any) => boolean
  toggleRow: (row: any, value: CheckedState) => void
  selectAllLabel: (label: string | undefined) => string
  selectRowLabel: (label: string | undefined) => string
}

interface ModeSignature {
  Args: Partial<DataTableColumnArgs<any, any>> &
    DataTableSelectionColumnArgs & {
      /** @internal The table. */
      dt: Renderer
      /** @internal The parts of Joinery's Table. */
      tp: TableParts
      /** @internal The row, in row mode. */
      row?: any
    }
  Blocks: { cell: [any]; header: [any] }
}

/** A sortable column's header: its content and an icon in a button that sorts. Else its content. */
const SortButton: TOC<{
  Args: { sortable?: boolean; onClick: () => void }
  Blocks: { default: [] }
}> = <template>
  {{~#if @sortable~}}
    <Button @variant="ghost" {{on "click" @onClick}}>
      {{yield}}
      <Icon @icon={{ArrowUpDown}} />
    </Button>
  {{~else~}}
    {{yield}}
  {{~/if~}}
</template>

/** `<t.Column>` in header mode: its header cell. */
export const HeadColumn: TOC<ModeSignature> = <template>
  {{~#let (@dt.headerOf @id) as |header|~}}
    {{~#if header~}}
      <@tp.Head data-align={{@align}} style={{@dt.widthOf @size}} {{head header}}>
        <SortButton @sortable={{@sortable}} @onClick={{fn @dt.toggleSorting header.column}}>
          {{~#if (has-block "header")~}}
            {{yield (@dt.headerContext header @label) to="header"}}
          {{~else~}}
            {{@label}}
          {{~/if~}}
        </SortButton>
      </@tp.Head>
    {{~/if~}}
  {{~/let~}}
</template>

/** `<t.Column>` in row mode: its cell in the row. */
export const RowColumn: TOC<ModeSignature> = <template>
  {{~#let (@dt.cellOf @row @id) as |cell|~}}
    {{~#if cell~}}
      <@tp.Cell data-align={{@align}}>
        {{~#if (has-block "cell")~}}
          {{yield (@dt.cellContext cell) to="cell"}}
        {{~else~}}
          {{@dt.text cell @format}}
        {{~/if~}}
      </@tp.Cell>
    {{~/if~}}
  {{~/let~}}
</template>

/** `<t.SelectionColumn>` in header mode: the checkbox that selects each row of the page. */
export const HeadSelection: TOC<ModeSignature> = <template>
  {{~#let (@dt.headerOf (if @id @id "select")) as |header|~}}
    {{~#if header~}}
      <@tp.Head {{head header}}>
        <Checkbox
          @checked={{@dt.pageSelection}}
          @onCheckedChange={{@dt.toggleAllPageRows}}
          aria-label={{@dt.selectAllLabel @selectAllLabel}}
        />
      </@tp.Head>
    {{~/if~}}
  {{~/let~}}
</template>

/** `<t.SelectionColumn>` in row mode: the checkbox that selects the row. */
export const RowSelection: TOC<ModeSignature> = <template>
  {{~#if (@dt.cellOf @row (if @id @id "select"))~}}
    <@tp.Cell>
      <Checkbox
        @checked={{@dt.isRowSelected @row}}
        @onCheckedChange={{fn @dt.toggleRow @row}}
        aria-label={{@dt.selectRowLabel @selectRowLabel}}
      />
    </@tp.Cell>
  {{~/if~}}
</template>

/** A declaration in a block that is not the columns block: nothing. */
export const InertColumn: TOC<{
  Args: Partial<DataTableColumnArgs<any, any>> & DataTableSelectionColumnArgs
  Blocks: { cell: [any]; header: [any] }
}> = <template></template>
