import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SplitViewHarness, the } from '@ember-joinery/test-support'
import SplitViewDemo from 'docs-app/examples/split-view-demo'

module('Example | split-view-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two columns; the toggle hides the sidebar, and the separator resizes it', async function () {
    await render(
      <template>
        <div style="width: 900px"><SplitViewDemo /></div>
      </template>,
    )
    const view = new SplitViewHarness()

    await view.read('isCompact').should.be.false()
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    await view.attributeOf('sidebar', 'aria-label').should.equal('Notebooks')
    await view.read('widthOf', 'sidebar').should.equal(180)
    await view.pressSeparator(0, 'End')
    // to its maximum
    await the(Math.abs(view.widthOf('sidebar') - 260) <= 2).should.be.true()

    await view.toggleSidebar()
    await view.read('visibility').should.equal('detail-only')
    await view.read('columnNames').should.eql(['detail'])
    await view.toggleSidebar()
    await the(view.has('sidebar')).should.be.true()
    await a11yAudit()
  })
})
