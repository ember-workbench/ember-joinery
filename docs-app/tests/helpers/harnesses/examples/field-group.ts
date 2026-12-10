import { FieldSetHarness } from '@ember-joinery/test-support'

/** A field set, with the link in its description. */
export class NotificationSet extends FieldSetHarness {
  get descriptionLink(): HTMLAnchorElement {
    return this.part('description').querySelector('a')!
  }
}
