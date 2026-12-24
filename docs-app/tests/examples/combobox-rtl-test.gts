import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ComboboxHarness, FieldHarness, the } from '@ember-joinery/test-support'
import ComboboxRtl from 'docs-app/examples/combobox-rtl'

module('Example | combobox-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic, categories pile up as chips', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ComboboxRtl /></DirectionProvider>
      </template>,
    )
    const field = new FieldHarness()
    await field.read('label').should.equal('الفئات')
    const combobox = new ComboboxHarness()
    // it starts with the first
    await combobox.read('chips').should.eql(['technology'])
    await combobox.textOf(combobox.chip('technology')).should.equal('التكنولوجيا')
    await combobox.read('placeholder').should.equal('أضف فئات')

    const chips = await combobox.boxOf(combobox.part('chips'))
    const chip = await combobox.boxOf(combobox.chip('technology'))
    // the first chip is at the right, the start
    await the(chip.right > chips.right - 20).should.be.true()

    await combobox.open()
    await combobox.attributeOf('content', 'dir').should.equal('rtl')
    await combobox.attributeOf('content', 'data-lang').should.equal('ar')
    // autoHighlight
    await combobox.read('highlighted').should.equal('technology')
    await combobox
      .read('itemTexts')
      .should.eql(['التكنولوجيا', 'التصميم', 'الأعمال', 'التسويق', 'التعليم', 'الصحة'])
    await combobox.pressItem('design')
    await combobox.read('chips').should.eql(['technology', 'design'])
    await a11yAudit()

    await combobox.removeChip('technology')
    await combobox.read('chips').should.eql(['design'])
    await a11yAudit()
  })
})
