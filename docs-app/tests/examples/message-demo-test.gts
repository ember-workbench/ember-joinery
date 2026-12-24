import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AvatarHarness,
  BubbleGroupHarness,
  MarkerHarness,
  MessageHarness,
  the,
} from '@ember-joinery/test-support'
import MessageDemo from 'docs-app/examples/message-demo'

/**
 * The audits, but for the initials' contrast, which show where an avatar's image fails: upstream
 * draws them `--muted-foreground` on `--muted`, under the 4.5:1 WCAG AA asks of their text (the
 * Avatar page's Accessibility notes say so). One audit runs every other rule on them; the other
 * checks the contrast of everything else.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
}

module('Example | message-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a conversation: your messages at the end, theirs at the start, and a typing status', async function () {
    await render(<template><MessageDemo /></template>)
    const messages = MessageHarness.findAll()
    await the(messages.map(message => message.align)).should.eql(['end', 'start', 'end', 'start'])
    await the(messages.map(message => message.bubbles.map(bubble => bubble.text))).should.eql([
      ['Deploying to prod real quick.'],
      ["It's 4:55 PM. On a Friday."],
      ["It's a one-line change."],
      ["It's always a one-line change 😭.", 'Alright, let me take a look.'],
    ])
    await the(messages.map(message => message.bubbles[0]!.variant)).should.eql([
      'default',
      'muted',
      'default',
      'muted',
    ])
    for (const message of messages) {
      const avatar = message.find(AvatarHarness)
      // its image, or its initials
      await the(avatar.isLoaded || avatar.isError).should.be.true()
    }
    const mine = messages[0]!.find(AvatarHarness)
    // named by its alt, or its initials
    await mine.read('label').should.equal(mine.isLoaded ? '@me' : 'ME')

    const [, , delivered, grouped] = messages
    await delivered!.read('footerText').should.equal('Delivered')
    const group = grouped!.find(BubbleGroupHarness)
    // two bubbles in a group
    await group.read('bubbles').should.have.length(2)
    await group.bubbles[1]!.read('reactionsLabel').should.equal('Reactions: thumbs up')

    const typing = new MarkerHarness()
    // announced as it changes
    await typing.read('isStatus').should.be.true()
    await typing.read('text').should.equal('Oliver is typing...')
    await typing.classesOf('content').should.include('shimmer')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
