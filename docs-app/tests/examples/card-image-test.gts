import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import CardImage from 'docs-app/examples/card-image'
import { EventCard } from 'docs-app/tests/helpers/harnesses/examples/card-image'

module('Example | card-image', function (hooks) {
  setupRenderingTest(hooks)

  test('a cover image above the header, with a badge in its action', async function () {
    await render(<template><CardImage /></template>)
    const card = new EventCard()
    await card.read('title').should.equal('Design systems meetup')
    await card
      .read('description')
      .should.equal('A practical talk on component APIs, accessibility, and shipping faster.')

    await card.attributeOf('cover', 'alt').should.equal('Event cover')
    // pt-0
    await card.styleOf('element', 'padding-top').should.equal('0px')
    const cover = await card.read('coverLayout')
    // at the top of the card
    await the(cover.top).should.equal(0)
    // as wide as the card
    await card.read('innerWidth').should.equal(cover.width)
    // 16:9
    await the(cover.height).should.equal(Math.round((cover.width * 9) / 16))
    // before the header
    await the(cover.top < (await card.read('headerTop'))).should.be.true()

    // the badge is the header's action
    await the(card.action.contains(card.badge.element)).should.be.true()
    await card.badge.read('text').should.equal('Featured')
    await card.badge.read('variant').should.equal('secondary')

    await card.view.read('label').should.equal('View Event')
    // w-full
    await card.read('viewWidth').should.equal((await card.read('footerWidth')) - 32)
    await a11yAudit()
  })
})
