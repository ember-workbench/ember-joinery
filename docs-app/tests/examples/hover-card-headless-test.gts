import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { HoverCardHarness } from '@ember-joinery/test-support'
import HoverCardHeadless from 'docs-app/examples/hover-card-headless'

module('Example | hover-card-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a card of your own on a link in a sentence, opened by focus too', async function () {
    await render(<template><HoverCardHeadless /></template>)
    const card = new HoverCardHarness()
    await card.tagNameOf('trigger').should.equal('a')
    await card.attributeOf('trigger', 'href').should.equal('https://ui.shadcn.com/')

    await card.focus()
    await card.read('isOpen').should.be.true()
    await card.read('side').should.equal('top')
    await card
      .read('text')
      .should.equal('Beautifully designed components, built with Radix UI and Tailwind CSS.')
    await card.blur()
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
