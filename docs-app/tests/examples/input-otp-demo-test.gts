import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness } from '@ember-joinery/test-support'
import InputOTPDemo from 'docs-app/examples/input-otp-demo'

module('Example | input-otp-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('six slots in one group, starting from a code', async function () {
    await render(<template><InputOTPDemo /></template>)
    const otp = new InputOTPHarness()
    await otp.read('maxLength').should.equal(6)
    await otp.read('groups').should.have.length(1)
    // @defaultValue
    await otp.read('chars').should.eql(['1', '2', '3', '4', '5', '6'])
    await otp.read('isComplete').should.be.true()

    await otp.focus()
    // focus selects the last character
    await otp.read('activeIndexes').should.eql([5])
    await otp.press('Backspace')
    await otp.typeIn('9')
    await otp.read('value').should.equal('123459')
    // named, though upstream leaves it unnamed
    await otp.read('label').should.equal('One-time password')
    await a11yAudit()
  })
})
