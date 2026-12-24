import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { focus, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { tab } from '@ember-joinery/test-support'
import FocusScopeTrap from 'docs-app/examples/focus-scope-trap'
import { ProfileEditorHarness } from 'docs-app/tests/helpers/harnesses/examples/focus-scope-trap'

module('Example | focus-scope-trap', function (hooks) {
  setupRenderingTest(hooks)

  test('focus moves in, Tab goes round inside, and focus returns on close', async function () {
    await render(<template><FocusScopeTrap /></template>)
    const editor = new ProfileEditorHarness()
    await editor.edit()
    await editor.read('isOpen').should.be.true()
    // focus moves to the first field
    await editor.isFocusedAt(editor.field('name')).should.be.true()

    await tab()
    await editor.isFocusedAt(editor.field('username')).should.be.true()
    await tab()
    await tab()
    await editor.isFocusedAt(editor.field('save')).should.be.true()
    await tab()
    // Tab from the last goes round to the first
    await editor.isFocusedAt(editor.field('name')).should.be.true()
    await tab({ shift: true })
    // and Shift+Tab back to the last
    await editor.isFocusedAt(editor.field('save')).should.be.true()

    await focus(editor.editButton)
    // focus can’t leave while it is open
    await editor.isFocusedAt(editor.field('save')).should.be.true()

    await editor.locate(editor.field('cancel')).click()
    await editor.read('isOpen').should.be.false()
    // focus returns to the button that opened it
    await editor.isFocusedAt('editButton').should.be.true()
    await a11yAudit()
  })

  test('saving closes it too, and returns focus', async function () {
    await render(<template><FocusScopeTrap /></template>)
    const editor = new ProfileEditorHarness()
    await editor.edit()
    await editor.locate(editor.field('username')).fill('countess')
    await editor.locate(editor.field('save')).click()
    await editor.read('summary').should.equal('Ada Lovelace (@countess)')
    await editor.isFocusedAt('editButton').should.be.true()
    await a11yAudit()
  })
})
