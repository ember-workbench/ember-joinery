import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness } from '@ember-joinery/test-support'
import InputOTPFourDigits from 'docs-app/examples/input-otp-four-digits'

module('Example | input-otp-four-digits', function (hooks) {
  setupRenderingTest(hooks)

  test('a four-digit PIN, digits only', async function () {
    await render(<template><InputOTPFourDigits /></template>)
    const pin = new InputOTPHarness()
    await pin.read('maxLength').should.equal(4)
    await pin.attributeOf('input', 'pattern').should.equal('^\\d+$')
    await pin.attributeOf('input', 'inputmode').should.equal('numeric')

    await pin.typeIn('1a2')
    // a letter is refused
    await pin.read('value').should.equal('12')
    await pin.paste('3456')
    // a paste is cut to four
    await pin.read('value').should.equal('1234')
    await pin.read('isComplete').should.be.true()
    await a11yAudit()
  })
})
