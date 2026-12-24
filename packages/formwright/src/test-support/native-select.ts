import { SelectHarness } from '@ember-formwright/test-support'

const collapse = (text: string | null | undefined): string =>
  (text ?? '').replace(/\s+/g, ' ').trim()

/**
 * A `native-select` field, Joinery's Native Select: Formwright's `SelectHarness` (`select(key)`,
 * `value`, `options`), which drives a native `<select>`. `optionText(key)` and `text` read what
 * each option shows: its label, or what the control's block writes for it.
 */
export class NativeSelectFieldHarness extends SelectHarness {
  static override controls = ['native-select']

  /** What the option with this key shows. Throws when there is none. */
  optionText(key: string): string {
    const option = this.element.querySelector(`option[data-test-fw-option="${CSS.escape(key)}"]`)
    if (!option) throw new Error(`Formwright harness: no option "${key}" in field "${this.path}"`)
    return collapse(option.textContent)
  }

  /** What the chosen option shows, or the placeholder's text while none is chosen. */
  get text(): string {
    const select = this.element.querySelector('select')
    return collapse(select?.selectedOptions[0]?.textContent)
  }
}
