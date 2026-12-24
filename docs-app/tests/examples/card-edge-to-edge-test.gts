import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CardHarness, child, the } from '@ember-joinery/test-support'
import CardEdgeToEdge from 'docs-app/examples/card-edge-to-edge'

/** The terms card: a page object, with its footer's buttons declared by position. */
class TermsCard extends CardHarness {
  @child(ButtonHarness, { index: 0 }) declare decline: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare accept: ButtonHarness

  /** The terms, the content's scrolling region. */
  get terms(): HTMLElement {
    return this.content.firstElementChild as HTMLElement
  }

  /** Whether the terms are exactly as wide as the inside of the card. */
  get termsFillCard(): boolean {
    return this.terms.offsetWidth === this.element.clientWidth
  }

  /** Whether the terms hold more than they show. */
  get termsOverflow(): boolean {
    return this.terms.scrollHeight > this.terms.clientHeight
  }
}

module('Example | card-edge-to-edge', function (hooks) {
  setupRenderingTest(hooks)

  test('the terms run edge to edge, and scroll, above the footer', async function () {
    await render(<template><CardEdgeToEdge /></template>)
    const card = new TermsCard()
    await card.read('title').should.equal('Terms of Service')

    // as wide as the card
    await card.read('termsFillCard').should.be.true()
    // aligned with the inset
    await card.styleOf('terms', 'padding-left').should.equal('16px')
    await card.styleOf('terms', 'overflow-y').should.equal('scroll')
    // it scrolls
    await card.read('termsOverflow').should.be.true()
    // a keyboard can scroll it
    await card.attributeOf('terms', 'tabindex').should.equal('0')
    // no section gap before the footer
    await card.styleOf('content', 'margin-bottom').should.equal('-16px')

    await card.decline.read('label').should.equal('Decline')
    await card.decline.read('variant').should.equal('outline')
    await card.accept.read('label').should.equal('Accept')
    await card.accept.read('variant').should.equal('default')
    await the(flexAlignment(await card.styleOf('footer', 'justify-content'))).should.equal(
      'flex-end',
    )
    await a11yAudit()
  })
})
