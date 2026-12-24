import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SheetHarness, the } from '@ember-joinery/test-support'
import SheetSide from 'docs-app/examples/sheet-side'

module('Example | sheet-side', function (hooks) {
  setupRenderingTest(hooks)

  test('one sheet from each edge', async function () {
    await render(<template><SheetSide /></template>)
    const sheets = SheetHarness.findAll()
    await the(sheets.map(sheet => new ButtonHarness({ within: sheet }).text)).should.eql([
      'top',
      'right',
      'bottom',
      'left',
    ])

    for (const sheet of sheets) {
      await sheet.open()
      const side = sheet.side!
      for (const animation of sheet.content!.getAnimations()) animation.finish()
      const rect = await sheet.boxOf('content')
      if (side === 'top' || side === 'bottom') {
        // `${side}: at most half the screen`
        await the(rect.height <= window.innerHeight / 2 + 1).should.be.true()
      }
      // `${side}: named by its title`
      await sheet.read('label').should.equal('Edit profile')
      await a11yAudit()
      await sheet
        .findAll(ButtonHarness)
        .find(button => button.text === 'Cancel')!
        .click()
      // `${side}: its Cancel closes it`
      await sheet.read('isOpen').should.be.false()
    }
    await a11yAudit()
  })
})
