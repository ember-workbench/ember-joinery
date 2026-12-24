import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness, tab } from '@ember-joinery/test-support'
import InputOTPDisabled from 'docs-app/examples/input-otp-disabled'

module('Example | input-otp-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled code, dimmed and out of the tab order', async function () {
    await render(<template><InputOTPDisabled /></template>)
    const otp = new InputOTPHarness()
    await otp.read('isDisabled').should.be.true()
    await otp.attributeOf('input', 'id').should.equal('disabled')
    await otp.read('chars').should.eql(['1', '2', '3', '4', '5', '6'])
    // has-disabled:opacity-50
    await otp.styleOf('element', 'opacity').should.equal('0.5')
    await tab()
    await otp.read('isFocused').should.be.false()
    await a11yAudit()
  })
})
