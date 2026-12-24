import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CommandDialogHarness } from '@ember-joinery/test-support'
import CommandWithShortcuts from 'docs-app/examples/command-shortcuts'
import { ShortcutCommand } from 'docs-app/tests/helpers/harnesses/examples/command-shortcuts'

module('Example | command-shortcuts', function (hooks) {
  setupRenderingTest(hooks)

  test('items show their shortcuts', async function () {
    await render(<template><CommandWithShortcuts /></template>)
    await new ButtonHarness().click()
    const palette = new CommandDialogHarness()
    const command = palette.find(ShortcutCommand)
    await command.read('headings').should.eql(['Settings'])
    await command.read('texts').should.eql(['Profile ⌘P', 'Billing ⌘B', 'Settings ⌘S'])
    for (const item of command.items) {
      await command.locate(command.shortcut(item)).should.not.be.absent()
    }
    await command.press('End')
    await command.read('selected').should.equal('Settings ⌘S')
    await a11yAudit()
  })
})
