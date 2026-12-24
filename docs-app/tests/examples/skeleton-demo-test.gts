import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SkeletonHarness, the } from '@ember-joinery/test-support'
import SkeletonDemo from 'docs-app/examples/skeleton-demo'

module('Example | skeleton-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a round avatar and two lines of text, pulsing', async function () {
    await render(<template><SkeletonDemo /></template>)
    const [avatar, first, second] = SkeletonHarness.findAll()
    // h-12 w-12
    await the([avatar!.width, avatar!.height]).should.eql([48, 48])
    // rounded-full
    await the(
      Number.parseFloat(await avatar!.styleOf('element', 'border-top-left-radius')) >= 24,
    ).should.be.true()
    await the([first!.width, first!.height]).should.eql([250, 16])
    await the([second!.width, second!.height]).should.eql([200, 16])
    // space-y-2
    await first!.styleOf('element', 'margin-bottom').should.equal('8px')
    for (const skeleton of [avatar!, first!, second!])
      await skeleton.read('isPulsing').should.be.true()
    await a11yAudit()
  })
})
