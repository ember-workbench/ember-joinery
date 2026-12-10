import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CardHarness } from '@ember-joinery/test-support'
import CollapsibleBasic from 'docs-app/examples/collapsible-basic'
import { ProductDetails } from 'docs-app/tests/helpers/harnesses/examples/collapsible-basic'

module('Example | collapsible-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a full-width ghost button in a card shows and hides the product details', async function () {
    await render(<template><CollapsibleBasic /></template>)
    const card = new CardHarness()
    const details = card.find(ProductDetails)
    const toggle = details.find(ButtonHarness)

    // the ghost Button is the trigger
    await details.read('trigger').should.equal(toggle.element)
    await toggle.read('variant').should.equal('ghost')
    await details.read('label').should.equal('Product details')
    await details.read('controlsContent').should.be.true()
    // w-full
    await details.read('triggerWidth').should.equal(details.innerWidth)
    // the chevron points down
    await details.styleOf('chevron', 'rotate').should.equal('none')
    // no fill while closed
    await details.styleOf('element', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    // the details start hidden
    await details.read('isShown').should.be.false()

    await details.open()
    await details.read('isOpen').should.be.true()
    await details
      .read('text')
      .should.equal(
        'This panel can be expanded or collapsed to reveal additional content. Learn More',
      )
    // the open panel takes the muted fill
    await details.styleOf('element', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // the chevron turns up
    await details.styleOf('chevron', 'rotate').should.equal('180deg')
    const learnMore = new ButtonHarness({ within: details.content! })
    await learnMore.read('label').should.equal('Learn More')
    await learnMore.read('size').should.equal('xs')

    await toggle.click()
    await details.read('isOpen').should.be.false()
    // the same button hides them again
    await details.read('isShown').should.be.false()
    await a11yAudit()
  })
})
