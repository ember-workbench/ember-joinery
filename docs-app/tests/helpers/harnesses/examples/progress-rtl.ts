import { FieldHarness } from '@ember-joinery/test-support'

/** The field, with the two parts of its label: the title and the percentage. */
export class UploadField extends FieldHarness {
  get labelTitle(): HTMLElement | null {
    return this.labelElement?.querySelectorAll('span')[0] ?? null
  }

  get labelPercent(): HTMLElement | null {
    return this.labelElement?.querySelectorAll('span')[1] ?? null
  }
}
