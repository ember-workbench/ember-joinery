import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness, the } from '@ember-joinery/test-support'
import InputOTPSeparator from 'docs-app/examples/input-otp-separator'

module('Example | input-otp-separator', function (hooks) {
  setupRenderingTest(hooks)

  test('three groups of two, with a separator between each', async function () {
    await render(<template><InputOTPSeparator /></template>)
    const otp = new InputOTPHarness()
    await otp.read('groups').should.have.length(3)
    await otp.read('separators').should.have.length(2)
    await otp.attributeOf(otp.separators[0]!, 'role').should.equal('separator')
    const first = await otp.boxOf(otp.groups[0]!)
    const second = await otp.boxOf(otp.groups[1]!)
    const separator = await otp.boxOf(otp.separators[0]!)
    // between them
    await the(first.right <= separator.left && separator.right <= second.left).should.be.true()

    await otp.typeIn('1234')
    // one code across the groups
    await otp.read('chars').should.eql(['1', '2', '3', '4', '', ''])
    await otp.read('activeIndex').should.equal(4)
    await a11yAudit()
  })
})
