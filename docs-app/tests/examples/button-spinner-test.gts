import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SpinnerHarness } from '@ember-joinery/test-support'
import ButtonSpinner from 'docs-app/examples/button-spinner'

module('Example | button-spinner', function (hooks) {
  setupRenderingTest(hooks)

  test('disabled buttons that show they are busy', async function () {
    await render(<template><ButtonSpinner /></template>)
    const [generating, downloading] = ButtonHarness.findAll()

    await generating!.read('label').should.equal('Generating')
    await generating!.read('isDisabled').should.be.true()
    await generating!.find(SpinnerHarness).read('label').should.equal('Loading')

    await downloading!.read('label').should.equal('Downloading')
    await downloading!.read('variant').should.equal('secondary')
    await downloading!.read('isDisabled').should.be.true()
    await downloading!.find(SpinnerHarness).read('role').should.equal('status')
    await a11yAudit()
  })
})
