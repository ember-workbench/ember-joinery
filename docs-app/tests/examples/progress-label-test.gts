import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ProgressHarness, the } from '@ember-joinery/test-support'
import ProgressLabel from 'docs-app/examples/progress-label'
import { ProgressField } from 'docs-app/tests/helpers/harnesses/examples/progress-label'

module('Example | progress-label', function (hooks) {
  setupRenderingTest(hooks)

  test('a bar at 66%, named by the label above it', async function () {
    await render(<template><ProgressLabel /></template>)
    const field = new ProgressField()
    const upload = field.find(ProgressHarness)

    await upload.read('value').should.equal(66)
    await upload.read('label').should.equal('Upload progress 66%')
    await field.read('label').should.equal('Upload progress 66%')
    const [title, percent] = field.labelSpans
    const titleBox = await field.boxOf(title!)
    const percentBox = await field.boxOf(percent!)
    // the percentage at the far end
    await the(Math.round(percentBox.right)).should.equal(
      Math.round((await field.boxOf('labelElement')).right),
    )
    await the(titleBox.right < percentBox.left).should.be.true()
    await a11yAudit()
  })
})
