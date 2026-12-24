import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SkeletonHarness, the } from '@ember-joinery/test-support'
import SkeletonForm from 'docs-app/examples/skeleton-form'

module('Example | skeleton-form', function (hooks) {
  setupRenderingTest(hooks)

  test('two labelled fields and a button, loading', async function () {
    await render(<template><SkeletonForm /></template>)
    const sizes = SkeletonHarness.findAll().map(skeleton => skeleton.height)
    // label, input, label, input, button
    await the(sizes).should.eql([16, 32, 16, 32, 32])
    const [label, input, , , button] = SkeletonHarness.findAll()
    // w-20
    await label!.read('width').should.equal(80)
    // w-24
    await button!.read('width').should.equal(96)
    // the inputs are full width
    await the(input!.width > button!.width).should.be.true()
    await a11yAudit()
  })
})
