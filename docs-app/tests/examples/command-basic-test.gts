import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CommandDialogHarness } from '@ember-joinery/test-support'
import CommandBasic from 'docs-app/examples/command-basic'

module('Example | command-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a button opens a command menu in a dialog', async function () {
    await render(<template><CommandBasic /></template>)
    const button = new ButtonHarness()
    const palette = new CommandDialogHarness()
    await button.read('text').should.equal('Open Menu')
    await palette.read('isOpen').should.be.false()
    await a11yAudit()

    await button.click()
    await palette.read('isOpen').should.be.true()
    await palette.read('label').should.equal('Command Palette')
    // focus is in the search box
    await palette.command.read('hasFocus').should.be.true()
    await palette.command.read('itemValues').should.eql(['Calendar', 'Search Emoji', 'Calculator'])
    await a11yAudit()

    await palette.command.search('calc')
    await palette.command.read('itemValues').should.eql(['Calculator'])
    await palette.pressEscape()
    await palette.read('isOpen').should.be.false()
    // focus goes back to the button
    await button.isFocusedAt().should.be.true()
  })
})
