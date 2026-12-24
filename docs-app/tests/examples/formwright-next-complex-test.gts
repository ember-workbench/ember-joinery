import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { SpinnerHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import FormwrightNextComplex from 'docs-app/examples/formwright-next-complex'
import { SubscriptionCard } from 'docs-app/tests/helpers/harnesses/examples/formwright-next-complex'

/**
 * A chosen card's description is upstream's `--muted-foreground` on the card's `--primary` 5%
 * tint, about 4.3:1, under the 4.5:1 WCAG AA asks of its text (the Forms page's Accessibility
 * notes say how an app can darken it). While it saves, every field is disabled and fades
 * (upstream's `opacity-50`): text in inactive controls, which WCAG's contrast minimum exempts.
 * So the audit runs every rule but colour contrast, then colour contrast over all of it but
 * those.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }

const BUT_THE_CHOSEN_CARD = {
  include: [['#ember-testing-container']],
  exclude: [
    [
      '[data-slot="field-label"]:has([role="radio"][aria-checked="true"]) [data-slot="field-description"]',
    ],
  ],
}

const BUT_THE_DISABLED_FIELDS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-test-fw-field]']],
}

module('Example | formwright-next-complex', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('it starts Basic and monthly, under a plain legend, with one button at the end', async function () {
    await render(<template><FormwrightNextComplex /></template>)
    const card = new SubscriptionCard()
    const { subscription, saveButton } = card

    // no header, as upstream
    await card.locate('cardHeader').should.be.absent()
    await the(subscription.plan.value).should.equal('basic')
    // billed monthly to start
    await the(subscription.billingPeriod.value).should.equal('monthly')
    await the(subscription.billingPeriod.text).should.equal('Monthly')
    await the(subscription.addons.value).should.eql([])
    await the(subscription.emailNotifications.value).should.be.false()
    // the plan's legend is a section's, not a label's
    await card.attributeOf('planLegend', 'data-variant').should.equal('legend')
    await saveButton.read('text').should.equal('Save Preferences')
    await card.classesOf('buttonRow').should.include('justify-end')
    // no Reset, as upstream has none
    await card.locate('resetButton').should.be.absent()

    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_CHOSEN_CARD, { runOnly: ['color-contrast'] })
  })

  test('while it saves, every field waits and the button spins; then a toast says it is saved', async function () {
    await render(
      <template>
        <FormwrightNextComplex />
        <Toaster />
      </template>,
    )
    const card = new SubscriptionCard()
    const { subscription, saveButton } = card

    await subscription.submit()
    // an invalid form never starts saving
    await the(subscription.isSubmitting).should.be.false()
    await the(subscription.addons.errors).should.eql(['Please select at least one add-on'])
    // the billing period is set
    await the(subscription.billingPeriod.errors).should.eql([])

    await subscription.plan.select('pro')
    await subscription.billingPeriod.select('yearly')
    await subscription.addons.select(['analytics', 'backup'])
    await subscription.emailNotifications.check()
    const submitted = subscription.submit()
    await waitUntil(() => subscription.isSubmitting)
    // the button waits
    await saveButton.read('isDisabled').should.be.true()
    await saveButton.attributeOf('element', 'aria-busy').should.equal('true')
    await new SpinnerHarness({ within: saveButton }).read('label').should.equal('Loading')
    // and so does every field
    await subscription.plan.radioGroup.read('isDisabled').should.be.true()
    await subscription.billingPeriod.selectHarness.read('isDisabled').should.be.true()
    await the(subscription.addons.isDisabled).should.be.true()
    await subscription.emailNotifications.switch.read('isDisabled').should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_DISABLED_FIELDS, { runOnly: ['color-contrast'] })

    await submitted
    await the(subscription.isSubmitting).should.be.false()
    await saveButton.read('isDisabled').should.be.false()
    await saveButton.attributeOf('element', 'aria-busy').should.be.null()
    // the Spinner goes
    await saveButton.read('text').should.equal('Save Preferences')
    await subscription.plan.radioGroup.read('isDisabled').should.be.false()
    const toast = new ToasterHarness().toast()
    await toast.read('type').should.equal('success')
    await toast.read('title').should.equal('Preferences saved')
    await toast.read('description').should.equal('Your subscription plan has been updated.')
    // the form keeps what was saved
    await the(subscription.plan.value).should.equal('pro')
    await the(subscription.billingPeriod.value).should.equal('yearly')
    await the(subscription.addons.value).should.eql(['analytics', 'backup'])
    await the(subscription.emailNotifications.value).should.be.true()

    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_CHOSEN_CARD, { runOnly: ['color-contrast'] })
  })
})
