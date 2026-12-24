import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SheetHarness } from '@ember-joinery/test-support'
import SheetNoCloseButton from 'docs-app/examples/sheet-no-close-button'

module('Example | sheet-no-close-button', function (hooks) {
  setupRenderingTest(hooks)

  test('a press outside closes it', async function () {
    await render(<template><SheetNoCloseButton /></template>)
    const sheet = new SheetHarness()
    await sheet.textOf('trigger').should.equal('Open Sheet')
    await sheet.open()
    await sheet.read('side').should.equal('right')
    await sheet.read('closeButton').should.be.null()
    await sheet.read('label').should.equal('No Close Button')
    await a11yAudit()

    await sheet.pressOutside()
    await sheet.read('isOpen').should.be.false()
    await sheet.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
