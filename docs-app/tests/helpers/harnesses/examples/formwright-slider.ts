import { SliderFieldHarness } from '@ember-joinery/formwright/test-support'

/** A slider field, with the id of its hint. */
export class HintedSliderField extends SliderFieldHarness {
  /** The id of the field's hint. */
  get hintId(): string {
    return this.element.querySelector('[data-test-fw-hint]')!.id
  }
}
