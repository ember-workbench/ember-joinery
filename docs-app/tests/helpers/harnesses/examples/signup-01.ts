import {
  ButtonHarness,
  CardHarness,
  FieldGroupHarness,
  FieldHarness,
  InputHarness,
  child,
} from '@ember-joinery/test-support'

/** The signup card, as a page object. */
export class SignupCard extends CardHarness {
  @child(FieldGroupHarness) declare fields: FieldGroupHarness
  @child(InputHarness, { index: 0 }) declare name: InputHarness
  @child(InputHarness, { index: 1 }) declare email: InputHarness
  @child(InputHarness, { index: 2 }) declare password: InputHarness
  @child(InputHarness, { index: 3 }) declare confirm: InputHarness
  @child(ButtonHarness, { index: 0 }) declare create: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare google: ButtonHarness

  get form(): HTMLFormElement {
    return this.element.querySelector('form')!
  }

  field(index: number): FieldHarness {
    return new FieldHarness({ index, within: this })
  }

  /** Whether the form's fields are all valid. */
  get isValid(): boolean {
    return this.form.checkValidity()
  }

  /** Whether the last field holds the Google button. */
  get actionsHoldGoogle(): boolean {
    return this.field(4).element.contains(this.google.element)
  }

  /** Whether the last field is in a field group other than the form's. */
  get actionsHaveOwnGroup(): boolean {
    return this.field(4).element.closest('[data-slot="field-group"]') !== this.fields.element
  }
}
