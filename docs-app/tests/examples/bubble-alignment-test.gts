import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BubbleHarness, the } from '@ember-joinery/test-support'
import BubbleAlignment from 'docs-app/examples/bubble-alignment'

/** A bubble, with the thread that holds it. */
class ThreadBubble extends BubbleHarness {
  get thread(): HTMLElement {
    return this.element.parentElement!
  }
}

module('Example | bubble-alignment', function (hooks) {
  setupRenderingTest(hooks)

  test('one bubble at the start, the default, and one at the end', async function () {
    await render(<template><BubbleAlignment /></template>)
    const [start, end] = ThreadBubble.findAll()
    const thread = await start!.boxOf('thread')

    await start!.read('align').should.equal('start')
    await start!.read('variant').should.equal('muted')
    await the(Math.round((await start!.boxOf()).left)).should.equal(Math.round(thread.left))
    await end!.read('align').should.equal('end')
    await the(Math.round((await end!.boxOf()).right)).should.equal(Math.round(thread.right))
    await end!
      .read('text')
      .should.equal('This bubble is aligned to the end. Use this for user messages.')
    await a11yAudit()
  })
})
