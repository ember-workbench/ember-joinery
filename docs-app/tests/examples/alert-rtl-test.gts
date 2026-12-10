import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the } from '@ember-joinery/test-support'
import AlertRtl from 'docs-app/examples/alert-rtl'
import { IconAlert } from 'docs-app/tests/helpers/harnesses/examples/alert-rtl'

module('Example | alert-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the icon is on the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><AlertRtl /></DirectionProvider>
      </template>,
    )
    const [payment, feature] = IconAlert.findAll()
    await payment!.read('title').should.equal('تم الدفع بنجاح')
    await feature!.read('title').should.equal('ميزة جديدة متاحة')
    for (const alert of [payment!, feature!]) {
      const icon = await alert.boxOf('icon')
      const title = await alert.boxOf(alert.part('title'))
      // the icon is right of the title
      await the(icon.left > title.left).should.be.true()
      await alert.styleOf('element', 'direction').should.equal('rtl')
    }
    await a11yAudit()
  })
})
