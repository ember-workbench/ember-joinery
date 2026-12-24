import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InspectorHarness } from '@ember-joinery/test-support'
import InspectorCompact from 'docs-app/examples/inspector-compact'

module('Example | inspector-compact', function (hooks) {
  setupRenderingTest(hooks)

  test('the pane is a sheet from the bottom, closed at the start', async function () {
    await render(
      <template>
        <div style="width: 900px"><InspectorCompact /></div>
      </template>,
    )
    const inspector = new InspectorHarness()

    await inspector.read('isCompact').should.be.true()
    await inspector.read('isOpen').should.be.false()
    await inspector.open()
    await inspector.sheet.read('side').should.equal('bottom')
    await inspector.sheet.read('label').should.equal('Photo details')
    await inspector.read('title').should.equal('Details')
    await a11yAudit()
    await inspector.close()
    await inspector.read('isOpen').should.be.false()
  })
})
