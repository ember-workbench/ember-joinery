import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CollapsibleHarness, the } from '@ember-joinery/test-support'
import CollapsibleHeadless from 'docs-app/examples/collapsible-headless'

module('Example | collapsible-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a disclosure styled by its own CSS, animated from the measured height', async function () {
    await render(<template><CollapsibleHeadless /></template>)
    const disclosure = new CollapsibleHarness()
    await disclosure.read('label').should.equal('Can I use this in my project? +')
    await disclosure.read('controlsContent').should.be.true()

    await disclosure.open()
    await disclosure.read('label').should.equal('Can I use this in my project? −')
    await disclosure
      .read('text')
      .should.equal(
        'Yes. Free to use for personal and commercial projects. No attribution required.',
      )
    // measured for the animation
    await the(
      Boolean(disclosure.content!.style.getPropertyValue('--radix-collapsible-content-height')),
    ).should.be.true()

    await disclosure.close()
    // hidden once its closing animation ends
    await disclosure.read('isShown').should.be.false()
    await a11yAudit()
  })
})
