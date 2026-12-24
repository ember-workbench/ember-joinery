import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import CollapsibleRtl from 'docs-app/examples/collapsible-rtl'
import { Order } from 'docs-app/tests/helpers/harnesses/examples/collapsible-rtl'

module('Example | collapsible-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the toggle sits at the left of the title', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CollapsibleRtl /></DirectionProvider>
      </template>,
    )
    const order = new Order()
    const toggle = order.find(ButtonHarness)
    await toggle.read('label').should.equal('تبديل التفاصيل')

    const toggleBox = await toggle.boxOf()
    const titleBox = await order.boxOf('heading')
    // the title starts on the right, the toggle ends the row on the left
    await the(toggleBox.right <= titleBox.left).should.be.true()

    await order.open()
    await order
      .read('text')
      .should.equal('عنوان الشحن 100 Market St, San Francisco العناصر 2x سماعات الاستوديو')
    await a11yAudit()
  })
})
