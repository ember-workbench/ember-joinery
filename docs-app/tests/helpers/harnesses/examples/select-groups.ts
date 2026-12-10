import { SelectHarness } from '@ember-joinery/test-support'

/** The select, with the separators in its content. */
export class GroupedSelect extends SelectHarness {
  get separators(): Element[] {
    return Array.from(this.content?.querySelectorAll('[data-slot="select-separator"]') ?? [])
  }
}
