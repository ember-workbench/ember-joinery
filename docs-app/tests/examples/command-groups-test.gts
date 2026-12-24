import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, CommandDialogHarness } from '@ember-joinery/test-support'
import CommandWithGroups from 'docs-app/examples/command-groups'

module('Example | command-groups', function (hooks) {
  setupRenderingTest(hooks)

  test('groups, icons and a separator; a search hides the groups it empties', async function () {
    await render(<template><CommandWithGroups /></template>)
    await new ButtonHarness().click()
    const command = new CommandDialogHarness().command
    await command.read('headings').should.eql(['Suggestions', 'Settings'])
    await command.read('separators').should.have.length(1)
    await command
      .read('groupValues', 'Suggestions')
      .should.eql(['Calendar', 'Search Emoji', 'Calculator'])
    await a11yAudit()

    await command.press('ArrowDown', { altKey: true })
    // Alt+↓ jumps to the next group
    await command.read('selected').should.equal('Profile ⌘P')

    await command.search('bil')
    await command.read('headings').should.eql(['Settings'])
    await command.read('itemValues').should.eql(['Billing ⌘B'])
    await a11yAudit()
  })
})
