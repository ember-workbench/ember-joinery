import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness } from '@ember-joinery/test-support'
import InputOTPHeadless from 'docs-app/examples/input-otp-headless'

module('Example | input-otp-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('slots of its own, drawn from the state it yields', async function () {
    await render(<template><InputOTPHeadless /></template>)
    const code = new InputOTPHarness()
    await code.read('label').should.equal('Code sent to your phone')
    await code.read('slots').should.have.length(4)
    // its @containerClass
    await code.styleOf('element', 'display').should.equal('flex')

    await code.focus()
    await code.read('activeIndex').should.equal(0)
    // its own caret, where the next digit goes
    await code.read('hasCaret', 0).should.be.true()
    await code.typeIn('42')
    await code.read('chars').should.eql(['4', '2', '', ''])
    await code.read('hasCaret', 2).should.be.true()
    await a11yAudit()
  })
})
