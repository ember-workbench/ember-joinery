import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, SkeletonHarness, the } from '@ember-joinery/test-support'
import SkeletonCard from 'docs-app/examples/skeleton-card'

module('Example | skeleton-card', function (hooks) {
  setupRenderingTest(hooks)

  test("a card's title, description and image, loading", async function () {
    await render(<template><SkeletonCard /></template>)
    const card = new CardHarness()
    // nothing has loaded
    await card.read('text').should.equal('')

    // The header's two lines, two thirds and half of its 288px (max-w-xs, less 16px a side).
    const [title, description] = card.findAll(SkeletonHarness)
    await the(
      card.header.contains(title!.element) && card.header.contains(description!.element),
    ).should.be.true()
    // h-4 w-2/3
    await the([title!.width, title!.height]).should.eql([192, 16])
    // h-4 w-1/2
    await the([description!.width, description!.height]).should.eql([144, 16])

    // The content's 16:9 image, as wide as the content.
    const image = card.findAll(SkeletonHarness)[2]!
    await the(card.content.contains(image.element)).should.be.true()
    // aspect-video w-full
    await the([image.width, image.height]).should.eql([288, 162])
    await image.read('isPulsing').should.be.true()
    await a11yAudit()
  })
})
