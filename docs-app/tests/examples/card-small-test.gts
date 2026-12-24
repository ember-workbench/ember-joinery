import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CardHarness, the } from '@ember-joinery/test-support'
import CardSmall from 'docs-app/examples/card-small'

module('Example | card-small', function (hooks) {
  setupRenderingTest(hooks)

  test('a small card, with tighter spacing and a full-width button', async function () {
    await render(<template><CardSmall /></template>)
    const card = new CardHarness()
    await card.read('size').should.equal('sm')
    await card.read('title').should.equal('Small Card')
    await card.read('description').should.equal('This card uses the small size variant.')
    // the sm spacing
    await card.styleOf('element', 'padding-top').should.equal('12px')
    await the(await card.styleOf(card.part('title'), 'font-size')).should.equal('14px')

    const action = card.find(ButtonHarness)
    await action.read('label').should.equal('Action')
    await action.read('variant').should.equal('outline')
    await action.read('size').should.equal('sm')
    // w-full, inside the footer
    await the(action.element.offsetWidth).should.equal(card.footer.clientWidth - 24)
    await a11yAudit()
  })
})
