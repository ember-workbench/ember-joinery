import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, MessageHarness, the } from '@ember-joinery/test-support'
import MessageActions from 'docs-app/examples/message-actions'

module('Example | message-actions', function (hooks) {
  setupRenderingTest(hooks)

  test('named icon buttons in the footers: copy and feedback, and a retry for a failed send', async function () {
    await render(<template><MessageActions /></template>)
    const [reply, mine] = MessageHarness.findAll()

    const actions = reply!.findAll(ButtonHarness)
    // each icon-only button has a name
    await the(actions.map(button => button.label)).should.eql(['Copy', 'Like', 'Dislike'])
    await the(
      actions.every(button => button.variant === 'ghost' && button.size === 'icon'),
    ).should.be.true()
    for (const button of actions) {
      // in the footer
      await the(reply!.footer.contains(button.element)).should.be.true()
    }

    await mine!.read('align').should.equal('end')
    const retry = mine!.find(ButtonHarness)
    await retry.read('label').should.equal('Retry')
    await retry.read('size').should.equal('icon-xs')
    await mine!.textOf('footer').should.include('Failed to send')
    // gap-2
    await mine!.styleOf('footer', 'column-gap').should.equal('8px')
    await the(flexAlignment(await mine!.styleOf('footer', 'justify-content'))).should.equal(
      'flex-end',
    )
    await a11yAudit()
  })
})
