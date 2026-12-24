import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SkeletonHarness, the } from '@ember-joinery/test-support'
import SkeletonTable from 'docs-app/examples/skeleton-table'

module('Example | skeleton-table', function (hooks) {
  setupRenderingTest(hooks)

  test('five rows of three cells, loading', async function () {
    await render(<template><SkeletonTable /></template>)
    const cells = SkeletonHarness.findAll()
    await the(cells).should.have.length(15)
    const [first, second, third] = cells
    // w-24
    await second!.read('width').should.equal(96)
    // w-20
    await third!.read('width').should.equal(80)
    // the first cell takes the rest of the row (flex-1)
    await the(first!.width > second!.width).should.be.true()
    await a11yAudit()
  })
})
