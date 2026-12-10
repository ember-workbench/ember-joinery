import { RootHarness } from 'test-app/tests/helpers/fixture'

/**
 * The test root of the Formwright control tests. It finds the parts of the Formwright fields
 * that their harnesses do not name. A `scope` argument is a field's element (by default, the
 * test root).
 */
export class ControlsPageHarness extends RootHarness {
  /** The first element in `scope` with the `data-slot` `name`, or `null`. */
  slot(name: string, scope: Element = this.element): HTMLElement | null {
    return scope.querySelector<HTMLElement>(`[data-slot="${name}"]`)
  }

  /** Every element in `scope` with the `data-slot` `name`. */
  slots(name: string, scope: Element = this.element): HTMLElement[] {
    return [...scope.querySelectorAll<HTMLElement>(`[data-slot="${name}"]`)]
  }

  /** Every element in `scope` that has a `data-slot`. */
  slotted(scope: Element = this.element): HTMLElement[] {
    return [...scope.querySelectorAll<HTMLElement>('[data-slot]')]
  }

  /** The first `<fieldset>` in `scope`. */
  fieldsetOf(scope: Element = this.element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('fieldset')
  }

  /** The first `<legend>` in `scope`. */
  legendOf(scope: Element = this.element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('legend')
  }

  /** The first radio group (`role="radiogroup"`) in the test. */
  get radioGroup(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[role="radiogroup"]')
  }

  /** The Fields that choice cards put inside their labels. */
  get cardFields(): HTMLElement[] {
    return [
      ...this.element.querySelectorAll<HTMLElement>(
        'label[data-slot="field-label"] > [data-slot="field"]',
      ),
    ]
  }

  /** The first label in the checkbox group of `scope`. */
  checkboxGroupLabelOf(scope: Element = this.element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('[data-slot="checkbox-group"] label')
  }

  /** The invalid Fields of the choices in the checkbox group. */
  get invalidChoiceFields(): HTMLElement[] {
    return [
      ...this.element.querySelectorAll<HTMLElement>(
        '[data-slot="checkbox-group"] [data-slot="field"][data-invalid="true"]',
      ),
    ]
  }

  /** The first Field in the test that looks disabled. */
  get disabledField(): HTMLElement | null {
    return this.element.querySelector<HTMLElement>('[data-slot="field"][data-disabled="true"]')
  }

  /** The choice in `scope` whose Formwright option is `value`. */
  optionOf(value: string, scope: Element = this.element): HTMLElement | null {
    return scope.querySelector<HTMLElement>(`[data-test-fw-option="${value}"]`)
  }

  /** Every choice in `scope`. */
  optionsOf(scope: Element = this.element): HTMLElement[] {
    return [...scope.querySelectorAll<HTMLElement>('[data-test-fw-option]')]
  }

  /** The hint of the field in `scope`. */
  hintOf(scope: Element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('[data-test-fw-hint]')
  }

  /** The error region of the field in `scope`. */
  errorsOf(scope: Element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('[data-test-fw-errors]')
  }

  /** The character count of the field in `scope`. */
  characterCountOf(scope: Element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('[data-test-fw-count]')
  }

  /** The text input of the combobox in `scope`. */
  comboboxInputOf(scope: Element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('.jn-combobox-input')
  }

  /** The callout of the field in `scope`, which inline editing opens. */
  calloutOf(scope: Element): HTMLElement | null {
    return scope.querySelector<HTMLElement>('.fw-callout')
  }

  /** Whether the callout of the field in `scope` is open in the top layer. */
  isCalloutOpen(scope: Element): boolean {
    return this.calloutOf(scope)?.matches(':popover-open') ?? false
  }

  /** The card (the `<label>`) that holds a choice. */
  cardOf(option: Element): HTMLLabelElement | null {
    return option.closest('label')
  }

  /** The `<input>` of a rating item. */
  inputOf(item: Element): HTMLInputElement | null {
    return item.querySelector('input')
  }

  /** The `<label>` of a rating item. */
  labelOf(item: Element): HTMLLabelElement | null {
    return item.querySelector('label')
  }
}
