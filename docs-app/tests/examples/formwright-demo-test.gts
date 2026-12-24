import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { CardHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { InputFieldHarness, form } from '@ember-joinery/formwright/test-support'
import FormwrightDemo from 'docs-app/examples/formwright-demo'

class BugReport extends FormHarness {
  @field(InputFieldHarness) declare title: InputFieldHarness
  @field(InputFieldHarness) declare description: InputFieldHarness
}

/** The card, with its form. */
class BugReportCard extends CardHarness {
  @form(BugReport, 'bug-report') declare report: BugReport
}

module('Example | formwright-demo', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a submit shows each field its errors, and a valid one toasts the values', async function () {
    await render(
      <template>
        <FormwrightDemo />
        <Toaster />
      </template>,
    )
    const card = new BugReportCard()
    const { report } = card
    await the(report.title.label).should.equal('Bug Title')
    await the(report.title.placeholder).should.equal('Login button not working on mobile')
    await card.attributeOf(report.description.control, 'rows').should.equal('6')
    await card.textOf().should.include('0/100 characters')

    await report.submit()
    await the(report.title.errors).should.eql(['Bug title must be at least 5 characters.'])
    await the(report.description.errors).should.eql(['Description must be at least 20 characters.'])
    await a11yAudit()

    await report.title.fillIn('Login button broken')
    await report.reset()
    // Reset empties it again
    await the(report.title.value).should.equal('')

    await report.title.fillIn('Login button broken')
    await report.description.fillIn('The login button does nothing on mobile.')
    // the count follows the text
    await card.textOf().should.include('40/100 characters')
    // errors clear as they are fixed
    await the(report.title.errors).should.eql([])
    await report.submit()

    const toast = new ToasterHarness().toast()
    await toast.read('title').should.equal('You submitted the following values:')
    await the(JSON.parse(toast.description!)).should.eql({
      title: 'Login button broken',
      description: 'The login button does nothing on mobile.',
    })
    await a11yAudit()
  })
})
