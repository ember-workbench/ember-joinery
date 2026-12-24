import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InspectorHarness } from '@ember-joinery/test-support'
import InspectorDemo from 'docs-app/examples/inspector-demo'

module('Example | inspector-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the pane is open after the content; the trigger closes and opens it', async function () {
    await render(
      <template>
        <div style="width: 900px"><InspectorDemo /></div>
      </template>,
    )
    const inspector = new InspectorHarness()

    await inspector.read('isOpen').should.be.true()
    await inspector.read('isCompact').should.be.false()
    await inspector.read('title').should.equal('Document')
    // 14rem, from --inspector-width
    await inspector.read('width').should.equal(224)
    await inspector.close()
    await inspector.read('pane').should.be.null()
    await inspector.open()
    await inspector.textOf('pane').should.include('3,480')
    await a11yAudit()
  })
})
