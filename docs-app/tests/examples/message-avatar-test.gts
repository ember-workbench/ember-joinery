import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, MessageHarness, the } from '@ember-joinery/test-support'
import MessageAvatar from 'docs-app/examples/message-avatar'

/** The audits, but for the initials' contrast (see message-demo-test.gts). */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
}

module('Example | message-avatar', function (hooks) {
  setupRenderingTest(hooks)

  test('each message has an avatar at the bottom of its row, on its own side', async function () {
    await render(<template><MessageAvatar /></template>)
    const [build, question, logs] = MessageHarness.findAll()

    await build!.read('align').should.equal('start')
    await question!.read('align').should.equal('end')
    await logs!.read('align').should.equal('start')
    for (const message of [build!, question!, logs!]) {
      await message.read('hasAvatar').should.be.true()
      const avatar = message.find(AvatarHarness)
      await the(avatar.isLoaded || avatar.isError).should.be.true()
      await the(flexAlignment(await message.styleOf('avatar', 'align-self'))).should.equal(
        'flex-end',
      )
    }
    const row = await question!.boxOf()
    // your question's avatar is at the end
    await the(Math.round((await question!.boxOf('avatar')).right)).should.equal(
      Math.round(row.right),
    )
    await question!.bubbles[0]!.read('text').should.equal('Can you share the exact error?')
    await the(logs!.bubbles.map(bubble => bubble.text)).should.eql([
      "Here's the error from the logs",
      'Something went wrong with the build. The libraries are not installed correctly. Try running the build again.',
    ])
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
