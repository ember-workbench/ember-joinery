import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { tab } from '@ember-joinery/test-support'
import DialogHeadless from 'docs-app/examples/dialog-headless'
import { HeadlessDialog } from 'docs-app/tests/helpers/harnesses/examples/dialog-headless'

module('Example | dialog-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the behaviour, with your own look', async function () {
    await render(<template><DialogHeadless /></template>)
    const dialog = new HeadlessDialog()
    await dialog.open()

    await dialog.read('isInTopLayer').should.be.true()
    await dialog.read('isModal').should.be.true()
    await dialog.read('label').should.equal('Edit profile')
    // focus moves to the field
    await dialog.isFocusedAt('field').should.be.true()
    await tab()
    await tab()
    await tab()
    // and Tab goes round
    await dialog.isFocusedAt('field').should.be.true()
    await a11yAudit()

    await dialog.pressSave()
    // Save is a Close part
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
