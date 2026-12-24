import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AccordionHarness, the } from '@ember-joinery/test-support'
import AccordionDisabled from 'docs-app/examples/accordion-disabled'

module('Example | accordion-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('the premium item cannot be opened, and the keys pass over it', async function () {
    await render(<template><AccordionDisabled /></template>)
    const faq = new AccordionHarness()
    // nothing open to start
    await faq.read('openValues').should.eql([])
    await faq.read('isDisabled', 'item-2').should.be.true()
    await the(await faq.styleOf(faq.trigger('item-2'), 'opacity')).should.equal('0.5')

    await faq.toggle('item-2').catch(() => undefined)
    await faq.read('isOpen', 'item-2').should.be.false()

    await faq.focus('item-1')
    await faq.press('ArrowDown')
    await faq.read('focused').should.equal('item-3')
    await a11yAudit()
  })
})
