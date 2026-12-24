import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BubbleGroupHarness, BubbleHarness, the } from '@ember-joinery/test-support'
import BubbleDemo from 'docs-app/examples/bubble-demo'

module('Example | bubble-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a thread of bubbles on both sides, a group, and reactions read once by their label', async function () {
    await render(<template><BubbleDemo /></template>)
    const bubbles = BubbleHarness.findAll()
    await the(bubbles.map(bubble => [bubble.align, bubble.variant])).should.eql([
      ['end', 'default'],
      ['start', 'muted'],
      ['start', 'muted'],
      ['end', 'default'],
      ['start', 'muted'],
    ])
    await bubbles[0]!.read('text').should.equal("Hey there! what's up?")

    const group = new BubbleGroupHarness()
    await the(group.bubbles.map(bubble => bubble.text)).should.eql([
      'Hey! Want to see chat bubbles?',
      'I can group messages, switch sides, and keep the whole thread easy to scan.',
    ])
    const [, liked] = group.bubbles
    await liked!.read('reactionsLabel').should.equal('Reaction: thumbs up')
    // the emoji are read once, by the label
    await liked!.attributeOf('reactions', 'role').should.equal('img')

    const last = bubbles[4]!
    await last.read('reactionsLabel').should.equal('Reactions: thumbs up, fire, eyes, and 2 more')
    await last.textOf('reactions').should.equal('👍 🔥 👀 +2')
    await a11yAudit()
  })
})
