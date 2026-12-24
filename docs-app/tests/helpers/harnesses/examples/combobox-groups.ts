import { ComboboxHarness } from '@ember-joinery/test-support'

/** A combobox, with the separators between its groups. */
export class Combobox extends ComboboxHarness {
  get separators(): Element[] {
    return [...(this.content?.querySelectorAll('[data-slot="combobox-separator"]') ?? [])]
  }
}
