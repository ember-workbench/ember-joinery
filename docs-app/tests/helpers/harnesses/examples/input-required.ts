import { FieldHarness } from '@ember-joinery/test-support'

/** The field, with the star in its label. */
export class RequiredField extends FieldHarness {
  get star(): HTMLElement | null {
    return this.labelElement?.querySelector('span') ?? null
  }
}
