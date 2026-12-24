import { FieldHarness } from '@ember-joinery/test-support'

/** The field, with the two parts of its label. */
export class ProgressField extends FieldHarness {
  /** The spans of the label: the title, then the percentage. */
  get labelSpans(): HTMLSpanElement[] {
    return [...this.labelElement!.querySelectorAll('span')]
  }
}
