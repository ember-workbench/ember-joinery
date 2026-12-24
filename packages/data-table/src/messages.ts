import type { Message } from '@ember-joinery/primitives/i18n'

/**
 * Every string `@ember-joinery/data-table` shows or announces itself, in English, for a
 * translation catalog. An argument or a block still beats each one.
 */
export const messages = {
  selectAll: {
    id: 'joinery.data-table.selectAll',
    message: 'Select all',
    description: "The name of the selection column's header checkbox.",
  },
  selectRow: {
    id: 'joinery.data-table.selectRow',
    message: 'Select row',
    description: 'The name of the checkbox in each row of the selection column.',
  },
  selectColumn: {
    id: 'joinery.data-table.selectColumn',
    message: 'Select',
    description: "The selection column's name, for the column menu and the harness.",
  },
  noResults: {
    id: 'joinery.data-table.noResults',
    message: 'No results.',
    description: 'The text of the table body when no row matches.',
  },
} satisfies Record<string, Message>
