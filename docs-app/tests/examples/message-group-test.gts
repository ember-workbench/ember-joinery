import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, MessageGroupHarness, the } from '@ember-joinery/test-support'
import MessageGroup from 'docs-app/examples/message-group'

/** The audits, but for the initials' contrast (see message-demo-test.gts). */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
}

module('Example | message-group', function (hooks) {
  setupRenderingTest(hooks)

  test('two messages from one sender, the first with an empty avatar slot to line up', async function () {
    await render(<template><MessageGroup /></template>)
    const group = new MessageGroupHarness()
    const [first, last] = group.messages
    await group.read('messages').should.have.length(2)

    // a slot
    await first!.read('hasAvatar').should.be.true()
    // with nothing in it
    await first!.textOf('avatar').should.equal('')
    await first!.find(AvatarHarness).read('exists').should.be.false()
    await last!.find(AvatarHarness).read('exists').should.be.true()
    // both bubbles start in line
    await the(Math.round((await first!.boxOf('content')).left)).should.equal(
      Math.round((await last!.boxOf('content')).left),
    )
    // closer than the rows
    await group.styleOf('element', 'row-gap').should.equal('8px')
    await the(group.messages.map(message => message.bubbles[0]!.text)).should.eql([
      'I checked the registry addresses.',
      'The component and example JSON now live under the UI registry.',
    ])
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
