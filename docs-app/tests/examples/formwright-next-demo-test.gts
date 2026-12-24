import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { SpinnerHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import FormwrightNextDemo from 'docs-app/examples/formwright-next-demo'
import { BugReportCard } from 'docs-app/tests/helpers/harnesses/examples/formwright-next-demo'

/*

 * While it saves, the description's Input Group is disabled, and its count fades with it
 * (upstream's `opacity-50`), under the 4.5:1 AA asks of text. That is text in an inactive
 * control, which WCAG's contrast minimum exempts, so the audit then runs every rule but colour
 * contrast, and colour contrast over all of it but the disabled group's count.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }

const BUT_THE_DISABLED_COUNT = {
  include: [['#ember-testing-container']],
  exclude: [['[data-test-fw-field="description"] [data-slot="input-group-addon"]']],
}

module('Example | formwright-next-demo', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('while it saves, the fields wait and the button spins; then it thanks you and empties', async function () {
    await render(
      <template>
        <FormwrightNextDemo />
        <Toaster />
      </template>,
    )
    const card = new BugReportCard()
    const { report, submitButton } = card
    // no Reset, as upstream has none
    await card.locate('resetButton').should.be.absent()
    await submitButton.read('text').should.equal('Submit')

    await report.submit()
    // an invalid form never starts saving
    await the(report.isSubmitting).should.be.false()
    await the(report.title.errors).should.eql(['Bug title must be at least 5 characters.'])
    await the(report.description.errors).should.eql(['Description must be at least 20 characters.'])

    await report.title.fillIn('Login button broken')
    await report.description.fillIn('The login button does nothing on mobile.')
    const submitted = report.submit()
    await waitUntil(() => report.isSubmitting)
    // the button waits
    await submitButton.read('isDisabled').should.be.true()
    await submitButton.attributeOf('element', 'aria-busy').should.equal('true')
    await new SpinnerHarness({ within: submitButton }).read('label').should.equal('Loading')
    // and so do the fields
    await card.read('isDisabled', 'title').should.be.true()
    await card.read('isDisabled', 'description').should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_DISABLED_COUNT, { runOnly: ['color-contrast'] })

    await submitted
    await the(report.isSubmitting).should.be.false()
    await submitButton.read('isDisabled').should.be.false()
    await submitButton.attributeOf('element', 'aria-busy').should.be.null()
    // the Spinner goes
    await submitButton.read('text').should.equal('Submit')
    // the form empties once it is saved
    await the(report.title.value).should.equal('')
    await the(report.description.value).should.equal('')
    // with no errors
    await the(report.title.errors).should.eql([])
    await the(report.isDirty).should.be.false()
    const toast = new ToasterHarness().toast()
    await toast.read('title').should.equal('Thank you for your feedback')
    await toast
      .read('description')
      .should.equal("We'll review your report and get back to you soon.")
    await a11yAudit()
  })
})
