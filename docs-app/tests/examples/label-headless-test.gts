import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LabelHarness } from '@ember-joinery/test-support'
import LabelHeadless from 'docs-app/examples/label-headless'

module('Example | label-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a label names its input, and a click on it focuses the input', async function () {
    await render(<template><LabelHeadless /></template>)
    const label = new LabelHarness()
    await label.read('text').should.equal('Your email address')
    await label.attributeOf('control', 'id').should.equal('email-headless')
    await label.click()
    await label.isFocusedAt('control').should.be.true()
    await a11yAudit()
  })
})
