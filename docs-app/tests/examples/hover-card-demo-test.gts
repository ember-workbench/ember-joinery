import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, HoverCardHarness } from '@ember-joinery/test-support'
import HoverCardDemo from 'docs-app/examples/hover-card-demo'

module('Example | hover-card-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('resting the pointer on the link shows the card, and moving away hides it', async function () {
    await render(<template><HoverCardDemo /></template>)
    const card = new HoverCardHarness()
    const button = new ButtonHarness()
    await card.read('trigger').should.equal(button.element)
    await button.read('variant').should.equal('link')

    await card.hover()
    await card.read('isOpen').should.be.true()
    await card
      .read('text')
      .should.equal(
        '@nextjs The React Framework – created and maintained by @vercel. Joined December 2021',
      )
    for (const animation of card.content!.getAnimations()) animation.finish()
    // w-64
    await card.styleOf('content', 'width').should.equal('256px')
    await card.styleOf('content', 'flex-direction').should.equal('column')
    await card.read('side').should.equal('bottom')
    await a11yAudit()

    await card.hoverContent()
    // the pointer can move onto the card
    await card.read('isOpen').should.be.true()
    await card.unhoverContent()
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
