import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NativeSelectHarness, the } from '@ember-joinery/test-support'
import NativeSelectRtl from 'docs-app/examples/native-select-rtl'

module('Example | native-select-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the chevron is on the left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><NativeSelectRtl /></DirectionProvider>
      </template>,
    )
    const status = new NativeSelectHarness()
    await status.read('label').should.equal('الحالة')
    await status.read('selectedText').should.equal('اختر الحالة')

    const box = await status.boxOf()
    const chevron = await status.boxOf('icon')
    // the chevron is on the left
    await the(chevron.left < box.left + box.width / 2).should.be.true()
    // with its room
    await status.styleOf('control', 'padding-left').should.equal('32px')

    await status.select('done')
    await status.read('selectedText').should.equal('منجز')
    await a11yAudit()
  })
})
