import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ProgressHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { InputFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightPassword from 'docs-app/examples/formwright-password'

/** The password field, with the type of its input. */
class PasswordField extends InputFieldHarness {
  get controlType(): string | null {
    return this.control.getAttribute('type')
  }
}

class PasswordForm extends FormHarness {
  static override formName = 'create-password'
  @field(PasswordField) declare password: PasswordField
}

module('Example | formwright-password', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('the meter fills as the password meets each requirement', async function () {
    await render(
      <template>
        <FormwrightPassword />
        <Toaster />
      </template>,
    )
    const form = new PasswordForm()
    const meter = new ProgressHarness()
    await the(form.password.controlType).should.equal('password')
    await meter.read('value').should.equal(0)

    await form.password.fillIn('short')
    // one of five: lower case
    await meter.read('value').should.equal(20)
    await form.submit()
    await the(form.password.errors).should.eql([
      'Password must be at least 8 characters',
      'Password must contain at least one uppercase letter',
      'Password must contain at least one number',
      'Password must contain at least one special character',
    ])
    await a11yAudit()

    await form.password.fillIn('Str0ng!pass')
    await meter.read('value').should.equal(100)
    await the(form.password.isInvalid).should.be.false()
    await form.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      password: 'Str0ng!pass',
    })
    await a11yAudit()
  })
})
