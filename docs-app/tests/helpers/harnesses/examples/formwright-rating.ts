import { RatingFieldHarness } from '@ember-joinery/formwright/test-support'

/** A rating field, with the id of its hint. */
export class HintedRatingField extends RatingFieldHarness {
  get hintId(): string {
    return this.element.querySelector('[data-test-fw-hint]')!.id
  }
}
