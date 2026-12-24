import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { DatePickerFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightDatePicker from 'docs-app/examples/formwright-date-picker'

class ProfileForm extends FormHarness {
  static override formName = 'profile'
  @field(DatePickerFieldHarness) declare dob: DatePickerFieldHarness
}

module('Example | formwright-date-picker', function (hooks) {
  setupRenderingTest(hooks)

  test('the button opens a calendar, and the day picked fills the field', async function () {
    await render(<template><FormwrightDatePicker /></template>)
    const profile = new ProfileForm()
    await the(profile.dob.text).should.equal('Select date')
    await the(profile.dob.isEmpty).should.be.true()
    await profile.dob.pick('1990-06-15')
    await the(profile.dob.text).should.equal('June 15, 1990')
    await the(profile.dob.isEmpty).should.be.false()
    await the(profile.dob.isDirty).should.be.true()
    await a11yAudit()
  })
})
