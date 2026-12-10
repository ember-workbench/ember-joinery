import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CommandDialogHarness } from '@ember-joinery/test-support'
import CommandHeadlessDialog from 'docs-app/examples/command-headless-dialog'
import { ExamplePage } from 'docs-app/tests/helpers/harnesses/examples/command-headless-dialog'

module('Example | command-headless-dialog', function (hooks) {
  setupRenderingTest(hooks)

  test('⌘K opens the palette, and choosing a command closes it', async function () {
    await render(<template><CommandHeadlessDialog /></template>)
    const palette = new CommandDialogHarness()
    const page = new ExamplePage()
    await palette.read('isOpen').should.be.false()

    await palette.pressHotkey('mod+k')
    await palette.read('isOpen').should.be.true()
    await palette.read('label').should.equal('Command Palette')
    await palette.command.read('hasFocus').should.be.true()
    // @overlayClass
    await palette.classesOf('overlay').should.include('bg-black/40')
    await a11yAudit()

    await palette.command.search('theme')
    await palette.command.press('Enter')
    await palette.read('isOpen').should.be.false()
    await page.textOf('ran').should.equal('Toggle Theme')

    await page.locate(page.openButton).click()
    // the button opens it too
    await palette.read('isOpen').should.be.true()
    await palette.pressEscape()
    await palette.read('isOpen').should.be.false()
    await page.isFocusedAt('openButton').should.be.true()
    await a11yAudit()
  })
})
