import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness } from '@ember-joinery/test-support'
import AccordionHeadless from 'docs-app/examples/accordion-headless'

module('Example | accordion-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('headings with triggers, each revealing its region', async function () {
    await render(<template><AccordionHeadless /></template>)
    const faq = new AccordionHarness()
    await faq
      .read('titles')
      .should.eql(['Is it accessible?', 'Is it styled?', 'Can it be animated?'])
    await faq.tagNameOf(faq.header('accessible')).should.equal('h3')

    await faq.open('styled')
    await faq.attributeOf(faq.content('styled'), 'role').should.equal('region')
    const triggerId = await faq.attributeOf(faq.trigger('styled'), 'id')
    await faq.attributeOf(faq.content('styled'), 'aria-labelledby').should.equal(triggerId)
    await faq.styleOf(faq.trigger('styled'), 'text-decoration-line').should.equal('underline')

    await faq.focus('accessible')
    await faq.press('End')
    await faq.read('focused').should.equal('animated')
    await a11yAudit()
  })
})
