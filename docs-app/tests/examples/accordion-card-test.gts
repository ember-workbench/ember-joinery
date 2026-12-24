import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness, CardHarness, the } from '@ember-joinery/test-support'
import AccordionCard from 'docs-app/examples/accordion-card'

module('Example | accordion-card', function (hooks) {
  setupRenderingTest(hooks)

  test('billing questions in a card, the first open, and every one can close', async function () {
    await render(<template><AccordionCard /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Subscription & Billing')
    await card
      .read('description')
      .should.equal('Common questions about your account, plans, payments and cancellations.')

    const faq = card.find(AccordionHarness)
    // the accordion is the card’s content
    await the(card.content.contains(faq.element)).should.be.true()
    await faq
      .read('titles')
      .should.eql([
        'What subscription plans do you offer?',
        'How does billing work?',
        'How do I cancel my subscription?',
      ])
    await faq.read('openValues').should.eql(['plans'])
    await faq
      .read('text', 'plans')
      .should.equal(
        'We offer three subscription tiers: Starter ($9/month), Professional ($29/month), and Enterprise ($99/month). Each plan includes increasing storage limits, API access, priority support, and team collaboration features.',
      )

    await faq.toggle('billing')
    // one at a time
    await faq.read('openValues').should.eql(['billing'])
    await faq
      .read('text', 'billing')
      .should.equal(
        "Billing occurs automatically at the start of each billing cycle. We accept all major credit cards, PayPal, and ACH transfers for enterprise customers. You'll receive an invoice via email after each payment.",
      )
    await faq.toggle('billing')
    // collapsible: none open
    await faq.read('openValues').should.eql([])

    await faq.focus('cancel')
    await faq.press('Home')
    // Home moves to the first question
    await faq.read('focused').should.equal('plans')
    await a11yAudit()
  })
})
