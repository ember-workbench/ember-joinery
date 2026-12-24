import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, EmptyHarness, IconHarness, the } from '@ember-joinery/test-support'
import EmptyRtl from 'docs-app/examples/empty-rtl'

module('Example | empty-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the actions run from the right and the arrow turns', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><EmptyRtl /></DirectionProvider>
      </template>,
    )
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('لا توجد مشاريع بعد')
    const [create, imported, learn] = empty.findAll(ButtonHarness)
    await create!.read('label').should.equal('إنشاء مشروع')
    // the first action is on the right
    await the((await create!.boxOf()).left > (await imported!.boxOf()).left).should.be.true()
    await learn!.read('label').should.equal('تعرف على المزيد')
    const arrow = learn!.find(IconHarness)
    // rtl:rotate-270
    await arrow.styleOf('element', 'rotate').should.equal('270deg')
    const box = await learn!.boxOf()
    const arrowBox = await arrow.boxOf()
    // at the inline end
    await the(arrowBox.left < box.left + box.width / 2).should.be.true()
    await a11yAudit()
  })
})
