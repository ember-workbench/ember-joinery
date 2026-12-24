import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness } from '@ember-joinery/test-support'
import AccordionBasic from 'docs-app/examples/accordion-basic'

module('Example | accordion-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('one item at a time, the first open to start', async function () {
    await render(<template><AccordionBasic /></template>)
    const faq = new AccordionHarness()
    await faq.read('itemValues').should.eql(['item-1', 'item-2', 'item-3'])
    await faq.read('openValues').should.eql(['item-1'])
    await faq.read('title', 'item-1').should.equal('How do I reset my password?')

    await faq.open('item-3')
    // opening one closes the other
    await faq.read('openValues').should.eql(['item-3'])
    await faq
      .read('text', 'item-3')
      .should.equal(
        'We accept all major credit cards, PayPal, and bank transfers. All payments are processed securely through our payment partners.',
      )
    await a11yAudit()
  })
})
