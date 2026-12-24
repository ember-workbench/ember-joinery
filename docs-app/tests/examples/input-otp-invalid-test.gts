import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness } from '@ember-joinery/test-support'
import InputOTPInvalid from 'docs-app/examples/input-otp-invalid'

module('Example | input-otp-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('every slot marked invalid, in three groups of two', async function () {
    await render(<template><InputOTPInvalid /></template>)
    const otp = new InputOTPHarness()
    await otp.read('isInvalid').should.be.true()
    await otp.read('chars').should.eql(['0', '0', '0', '0', '0', '0'])
    await otp.read('groups').should.have.length(3)
    for (const slot of otp.slots) await otp.attributeOf(slot, 'aria-invalid').should.equal('true')
    // has-aria-invalid:ring-3: the group rings
    await otp.styleOf(otp.groups[0]!, 'box-shadow').should.include(' 3px')

    await otp.focus()
    await otp.press('Backspace')
    // its code is the example’s, and still editable
    await otp.read('value').should.equal('00000')
    await a11yAudit()
  })
})
