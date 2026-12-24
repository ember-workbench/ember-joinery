import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import SpinnerButton from 'docs-app/examples/spinner-button'

module('Example | spinner-button', function (hooks) {
  setupRenderingTest(hooks)

  test('small disabled buttons, each with a spinner before its label', async function () {
    await render(<template><SpinnerButton /></template>)
    const buttons = ButtonHarness.findAll()
    await the(buttons.map(button => button.label)).should.eql([
      'Loading...',
      'Please wait',
      'Processing',
    ])
    await the(buttons.map(button => button.variant)).should.eql(['default', 'outline', 'secondary'])
    for (const button of buttons) {
      await button.read('size').should.equal('sm')
      await button.read('isDisabled').should.be.true()
      const spinner = button.find(SpinnerHarness)
      await spinner.read('label').should.equal('Loading')
      // Its own size-4, as upstream's: a small button's size-3.5 is for icons without one.
      await spinner.styleOf('element', 'width').should.equal('16px')
      const box = await button.boxOf()
      // at the inline start
      await the((await spinner.boxOf()).left < box.left + box.width / 2).should.be.true()
    }
    await a11yAudit()
  })
})
