import { FormHarness, field } from '@ember-formwright/test-support'
import { ButtonHarness, CardHarness } from '@ember-joinery/test-support'
import {
  CheckboxGroupFieldHarness,
  RadioGroupFieldHarness,
  SelectFieldHarness,
  SwitchFieldHarness,
  form,
} from '@ember-joinery/formwright/test-support'

export class SubscriptionForm extends FormHarness {
  @field(RadioGroupFieldHarness) declare plan: RadioGroupFieldHarness
  @field(SelectFieldHarness) declare billingPeriod: SelectFieldHarness
  @field(CheckboxGroupFieldHarness) declare addons: CheckboxGroupFieldHarness
  @field(SwitchFieldHarness) declare emailNotifications: SwitchFieldHarness
}

/** The card, with its form and its one button, Save Preferences. */
export class SubscriptionCard extends CardHarness {
  @form(SubscriptionForm, 'subscription-form') declare subscription: SubscriptionForm

  get saveButton(): ButtonHarness {
    return this.find(ButtonHarness)
  }

  /** The card's header, or `null`: the example has none. */
  get cardHeader(): HTMLElement | null {
    return this.element.querySelector('[data-slot="card-header"]')
  }

  /** The legend of the plan field. */
  get planLegend(): HTMLElement | null {
    return this.subscription.plan.element.querySelector('[data-slot="field-legend"]')
  }

  /** The element that holds the button. */
  get buttonRow(): HTMLElement | null {
    return this.saveButton.element.parentElement
  }

  /** The form's Reset button, or `null`: the example has none. */
  get resetButton(): HTMLElement | null {
    return this.element.querySelector('[data-test-fw-reset]')
  }
}
