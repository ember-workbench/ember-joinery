import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CommandHarness, the } from '@ember-joinery/test-support'
import CommandDemo from 'docs-app/examples/command-demo'

module('Example | command-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a command menu: type to filter, the arrows to move, Enter to choose', async function () {
    await render(<template><CommandDemo /></template>)
    const command = new CommandHarness()
    await the(command.input.placeholder).should.equal('Type a command or search...')
    await command.read('headings').should.eql(['Suggestions', 'Settings'])
    await command
      .read('itemValues')
      .should.eql([
        'Calendar',
        'Search Emoji',
        'Calculator',
        'Profile ⌘P',
        'Billing ⌘B',
        'Settings ⌘S',
      ])
    await command.read('isDisabled', 'Calculator').should.be.true()
    await command.read('selected').should.equal('Calendar')
    await command.read('status').should.equal('6 results')
    await a11yAudit()

    await command.press('ArrowDown')
    await command.press('ArrowDown')
    // past the disabled Calculator
    await command.read('selected').should.equal('Profile ⌘P')

    await command.search('set')
    await command.read('itemValues').should.eql(['Settings ⌘S'])
    await command.read('headings').should.eql(['Settings'])
    await command.read('separators').should.have.length(0)
    await command.read('status').should.equal('1 result')

    await command.search('nothing')
    await command.textOf('empty').should.equal('No results found.')
    await a11yAudit()
  })
})
