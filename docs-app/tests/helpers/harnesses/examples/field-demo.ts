import { FieldSetHarness } from '@ember-joinery/test-support'

/** A field set, with the field sets beside it. */
export class FieldSet extends FieldSetHarness {
  /** This field set and the ones beside it, in order. */
  get siblings(): HTMLElement[] {
    return [
      ...this.element.parentElement!.querySelectorAll<HTMLElement>(
        ':scope > [data-test-jn="field-set"]',
      ),
    ]
  }
}
