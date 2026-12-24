import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SkeletonHarness } from '@ember-joinery/test-support'
import SkeletonText from 'docs-app/examples/skeleton-text'

module('Example | skeleton-text', function (hooks) {
  setupRenderingTest(hooks)

  test('a paragraph loading: two full lines and a shorter last one', async function () {
    await render(<template><SkeletonText /></template>)
    const [first, second, last] = SkeletonHarness.findAll()
    await first!.read('width').should.equal(second!.width)
    // w-3/4
    await last!.read('width').should.equal(first!.width * 0.75)
    for (const line of [first!, second!, last!]) await line.read('height').should.equal(16)
    await a11yAudit()
  })
})
