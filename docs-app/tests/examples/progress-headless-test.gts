import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ProgressHarness } from '@ember-joinery/test-support'
import ProgressHeadless from 'docs-app/examples/progress-headless'

module('Example | progress-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('seven of twelve files, as its value label says', async function () {
    await render(<template><ProgressHeadless /></template>)
    const upload = new ProgressHarness()

    await upload.read('value').should.equal(7)
    await upload.read('max').should.equal(12)
    await upload.read('valueText').should.equal('7 of 12 files')
    await upload.read('percent').should.equal(58.33)
    await upload.attributeOf('indicator', 'style').should.equal('width: 58.33%')
    await a11yAudit()
  })
})
