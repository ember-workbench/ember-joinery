import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { FieldHarness, RadioGroupHarness, tab, the } from '@ember-joinery/test-support'
import RadioGroupRtl from 'docs-app/examples/radio-group-rtl'

module('Example | radio-group-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, each radio on the right of its label; the arrows swap', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><RadioGroupRtl /></DirectionProvider>
      </template>,
    )
    const spacing = new RadioGroupHarness()
    const [first] = FieldHarness.findAll()

    await spacing.read('value').should.equal('comfortable')
    await spacing.read('labelOf', 'default').should.equal('افتراضي')
    await first!.read('description').should.equal('تباعد قياسي لمعظم حالات الاستخدام.')
    // the radio comes first, on the right
    const radio = await spacing.boxOf(spacing.item('default'))
    await the(radio.left > (await first!.boxOf('labelElement')).right).should.be.true()
    await tab()
    await spacing.press('ArrowLeft')
    // ArrowLeft moves on, right to left
    await spacing.read('value').should.equal('compact')
    await a11yAudit()
  })
})
