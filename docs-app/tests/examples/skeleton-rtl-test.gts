import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { SkeletonHarness, the } from '@ember-joinery/test-support'
import SkeletonRtl from 'docs-app/examples/skeleton-rtl'

module('Example | skeleton-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the avatar is on the right and the lines start there', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><SkeletonRtl /></DirectionProvider>
      </template>,
    )
    const [avatar, first, second] = SkeletonHarness.findAll()
    const avatarBox = await avatar!.boxOf()
    const firstBox = await first!.boxOf()
    const secondBox = await second!.boxOf()
    // the avatar is on the right
    await the(avatarBox.left > firstBox.right).should.be.true()
    // both lines start at the right
    await the(secondBox.right).should.equal(firstBox.right)
    // the shorter one ends sooner
    await the(secondBox.left > firstBox.left).should.be.true()
    await a11yAudit()
  })
})
