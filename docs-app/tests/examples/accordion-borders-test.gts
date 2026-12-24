import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness } from '@ember-joinery/test-support'
import AccordionBorders from 'docs-app/examples/accordion-borders'

module('Example | accordion-borders', function (hooks) {
  setupRenderingTest(hooks)

  test('a bordered, rounded accordion with padded items', async function () {
    await render(<template><AccordionBorders /></template>)
    const faq = new AccordionHarness()
    // border
    await faq.styleOf('element', 'border-top-width').should.equal('1px')
    // rounded-lg
    await faq.styleOf('element', 'border-top-left-radius').should.not.equal('0px')

    const [first, , last] = faq.itemValues.map(value => faq.item(value))
    // border-b
    await faq.styleOf(first!, 'border-bottom-width').should.equal('1px')
    // last:border-b-0
    await faq.styleOf(last!, 'border-bottom-width').should.equal('0px')
    // px-4
    await faq.styleOf(first!, 'padding-left').should.equal('16px')

    await faq.read('openValues').should.eql(['billing'])
    await faq.open('security')
    await faq.read('openValues').should.eql(['security'])
    await a11yAudit()
  })
})
