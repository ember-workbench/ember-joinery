import { ComboboxHarness as BaseComboboxHarness } from '@ember-joinery/test-support'

/** A combobox, with the input group around its input. */
export class ComboboxHarness extends BaseComboboxHarness {
  /** The input group (`data-slot="input-group"`) around the input. */
  get inputGroup(): HTMLElement {
    return this.input!.closest<HTMLElement>('[data-slot="input-group"]')!
  }
}
