import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InspectorHarness } from '@ember-joinery/test-support'
import InspectorResizable from 'docs-app/examples/inspector-resizable'

module('Example | inspector-resizable', function (hooks) {
  setupRenderingTest(hooks)

  test('the separator resizes the pane with the keyboard, in its limits', async function () {
    await render(
      <template>
        <div style="width: 900px"><InspectorResizable /></div>
      </template>,
    )
    const inspector = new InspectorHarness()

    await inspector.read('label').should.equal('Photo details')
    await inspector.read('width').should.equal(224)
    await inspector.pressSeparator('ArrowLeft')
    await inspector.read('width').should.equal(240)
    await inspector.pressSeparator('End')
    await inspector.read('width').should.equal(320)
    await inspector.pressSeparator('Home')
    await inspector.read('width').should.equal(160)
    await a11yAudit()
  })
})
