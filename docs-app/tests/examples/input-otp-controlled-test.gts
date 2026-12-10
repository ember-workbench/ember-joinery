import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputOTPHarness } from '@ember-joinery/test-support'
import InputOTPControlled from 'docs-app/examples/input-otp-controlled'
import { ExamplePage } from 'docs-app/tests/helpers/harnesses/examples/input-otp-controlled'

module('Example | input-otp-controlled', function (hooks) {
  setupRenderingTest(hooks)

  test('the code is the example’s, and the text below says what it is', async function () {
    await render(<template><InputOTPControlled /></template>)
    const otp = new InputOTPHarness()
    const page = new ExamplePage()
    await page.textOf('message').should.equal('Enter your one-time password.')

    await otp.typeIn('123')
    await page.textOf('message').should.equal('You entered: 123')
    await otp.paste('456')
    await page.textOf('message').should.equal('You entered: 123456')
    await otp.read('isComplete').should.be.true()
    await otp.clear()
    await page.textOf('message').should.equal('Enter your one-time password.')
    await a11yAudit()
  })
})
