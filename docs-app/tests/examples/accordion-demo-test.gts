import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness } from '@ember-joinery/test-support'
import AccordionDemo from 'docs-app/examples/accordion-demo'

module('Example | accordion-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three questions, the first open, and every one can close', async function () {
    await render(<template><AccordionDemo /></template>)
    const faq = new AccordionHarness()
    await faq
      .read('titles')
      .should.eql([
        'What are your shipping options?',
        'What is your return policy?',
        'How can I contact customer support?',
      ])
    await faq.read('openValues').should.eql(['shipping'])
    await faq
      .read('text', 'shipping')
      .should.equal(
        'We offer standard (5-7 days), express (2-3 days), and overnight shipping. Free shipping on international orders.',
      )

    await faq.toggle('returns')
    // one at a time
    await faq.read('openValues').should.eql(['returns'])
    await faq.toggle('returns')
    // collapsible: none open
    await faq.read('openValues').should.eql([])

    await faq.focus('shipping')
    await faq.press('ArrowDown')
    // the arrow keys move between questions
    await faq.read('focused').should.equal('returns')
    await a11yAudit()
  })
})
