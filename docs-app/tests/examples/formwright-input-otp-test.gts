import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { InputOTPFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightInputOtp from 'docs-app/examples/formwright-input-otp'

class VerifyForm extends FormHarness {
  static override formName = 'verify'
  @field(InputOTPFieldHarness) declare code: InputOTPFieldHarness
}

module('Example | formwright-input-otp', function (hooks) {
  setupRenderingTest(hooks)

  test('the code takes six digits, in two groups', async function () {
    await render(<template><FormwrightInputOtp /></template>)
    const verify = new VerifyForm()
    await verify.code.otp.read('groups').should.have.length(2)
    await verify.code.otp.read('label').should.equal('Verification code')

    await verify.code.typeIn('12ab3')
    // it takes digits only
    await the(verify.code.value).should.equal('123')
    await verify.submit()
    await the(verify.code.errors).should.eql(['Enter all six digits.'])
    await a11yAudit()

    await verify.code.fillIn('123456')
    await the(verify.code.isComplete).should.be.true()
    await the(verify.code.isInvalid).should.be.false()
    await a11yAudit()
  })
})
