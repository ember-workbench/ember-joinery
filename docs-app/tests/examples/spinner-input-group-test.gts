import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputGroupHarness, SpinnerHarness } from '@ember-joinery/test-support'
import SpinnerInputGroup from 'docs-app/examples/spinner-input-group'

module('Example | spinner-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled input and textarea, validating, each with a spinner', async function () {
    await render(<template><SpinnerInputGroup /></template>)
    const [input, textarea] = InputGroupHarness.findAll()
    await input!.read('isDisabled').should.be.true()
    await textarea!.read('isDisabled').should.be.true()
    // has-disabled:opacity-50
    await input!.styleOf('element', 'opacity').should.equal('0.5')
    await input!.find(SpinnerHarness).read('exists').should.be.true()
    await textarea!.read('addonText', 'block-end').should.equal('Validating... Send')
    await textarea!.find(ButtonHarness).read('label').should.equal('Send')
    await a11yAudit()
  })
})
