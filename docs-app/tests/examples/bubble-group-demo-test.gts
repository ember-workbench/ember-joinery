import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BubbleGroupHarness, BubbleHarness, the } from '@ember-joinery/test-support'
import BubbleGroupDemo from 'docs-app/examples/bubble-group-demo'

module('Example | bubble-group-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three bubbles from you in a group, each aligned to the end', async function () {
    await render(<template><BubbleGroupDemo /></template>)
    const group = new BubbleGroupHarness()
    await the(group.bubbles.map(bubble => bubble.text)).should.eql([
      'You tell me!',
      'It worked yesterday. You broke it!',
      'Find the bug and fix it.',
    ])
    // align is on each bubble
    await the(group.bubbles.every(bubble => bubble.align === 'end')).should.be.true()

    const last = group.bubbles[2]!
    await last.read('reactionsLabel').should.equal('Reactions: eyes')
    await last.read('reactionsAlign').should.equal('start')
    // and two of theirs around it
    await the(BubbleHarness.findAll()).should.have.length(5)
    await a11yAudit()
  })
})
