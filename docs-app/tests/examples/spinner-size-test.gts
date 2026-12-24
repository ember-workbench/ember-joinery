import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SpinnerHarness, the } from '@ember-joinery/test-support'
import SpinnerSize from 'docs-app/examples/spinner-size'

module('Example | spinner-size', function (hooks) {
  setupRenderingTest(hooks)

  test('a size-* class sizes each spinner', async function () {
    await render(<template><SpinnerSize /></template>)
    const spinners = SpinnerHarness.findAll()
    const widths = await Promise.all(spinners.map(spinner => spinner.styleOf('element', 'width')))
    await the(widths).should.eql(['12px', '16px', '24px', '32px'])
    for (const spinner of spinners) {
      await spinner.read('label').should.equal('Loading')
      await spinner.read('role').should.equal('status')
    }
    await a11yAudit()
  })
})
