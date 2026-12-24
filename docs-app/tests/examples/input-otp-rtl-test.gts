import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { FieldHarness, InputOTPHarness, the } from '@ember-joinery/test-support'
import InputOTPRtl from 'docs-app/examples/input-otp-rtl'

module('Example | input-otp-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the code runs from the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><InputOTPRtl /></DirectionProvider>
      </template>,
    )
    const field = new FieldHarness()
    const otp = field.find(InputOTPHarness)
    // the FieldLabel names it
    await otp.read('label').should.equal('رمز التحقق')
    // @defaultValue
    await otp.read('chars').should.eql(['1', '2', '3', '4', '5', '6'])
    const first = await otp.boxOf(otp.slots[0]!)
    const last = await otp.boxOf(otp.slots[5]!)
    // the first slot is on the right
    await the(first.left > last.left).should.be.true()
    // the label starts at the right
    await the(Math.round((await field.boxOf('labelElement')).right)).should.equal(
      Math.round((await field.boxOf()).right),
    )
    // max-w-xs
    await field.styleOf('element', 'max-width').should.equal('320px')
    await a11yAudit()
  })
})
