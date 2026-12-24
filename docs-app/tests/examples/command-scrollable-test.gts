import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  CommandDialogHarness,
  CommandHarness,
  the,
} from '@ember-joinery/test-support'
import CommandManyItems from 'docs-app/examples/command-scrollable'

/** The command menu, with how far its list scrolls. */
class ScrollingCommand extends CommandHarness {
  /** Whether the list is taller than its box. */
  get overflows(): boolean {
    return this.list.scrollHeight > this.list.clientHeight
  }

  /** How far the list is scrolled down, in pixels. */
  get scrollTop(): number {
    return this.list.scrollTop
  }
}

module('Example | command-scrollable', function (hooks) {
  setupRenderingTest(hooks)

  test('a long list scrolls, and the selection stays in view', async function () {
    await render(<template><CommandManyItems /></template>)
    await new ButtonHarness().click()
    const command = new CommandDialogHarness().find(ScrollingCommand)
    await command.read('headings').should.eql(['Navigation', 'Actions', 'View', 'Account', 'Tools'])
    await command.read('status').should.equal('23 results')
    // the list scrolls
    await command.read('overflows').should.be.true()
    await command.read('scrollTop').should.equal(0)
    await a11yAudit()

    await command.press('End')
    await command.read('selected').should.equal('Code Editor')
    // the last item scrolled into view
    await command.read('scrollTop').should.be.above(0)
    const item = await command.boxOf(command.item('Code Editor'))
    const box = await command.boxOf('list')
    // all of it
    await the(item.bottom <= box.bottom + 1).should.be.true()

    await command.press('Home')
    // and back to the top, heading and all
    await command.read('scrollTop').should.equal(0)
    await a11yAudit()
  })
})
