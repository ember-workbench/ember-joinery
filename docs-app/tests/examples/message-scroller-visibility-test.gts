import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MessageScrollerHarness, the } from '@ember-joinery/test-support'
import MessageScrollerVisibility from 'docs-app/examples/message-scroller-visibility'
import { Outline } from 'docs-app/tests/helpers/harnesses/examples/message-scroller-visibility'

/** Two positions within a pixel: the test container's scale rounds a scroll to its pixels. */
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 1

module('Example | message-scroller-visibility', function (hooks) {
  setupRenderingTest(hooks)

  test('the outline marks the turn the reader is in, and jumps to any other', async function () {
    await render(<template><MessageScrollerVisibility /></template>)
    const chat = new MessageScrollerHarness()
    await chat.settle()
    const outline = new Outline()
    // it opens at the last turn
    await outline.read('bars').should.eql(['false', 'false', 'false', 'true'])

    await outline.hover()
    await outline.read('isOpen').should.be.true()
    await outline
      .read('entryTexts')
      .should.eql([
        'Review the incident handoff and tell me...',
        'What was the customer impact?',
        'What actions are open?',
        'Give me the follow-up checklist.',
      ])
    await outline.attributeOf(outline.entries[3]!, 'aria-current').should.equal('location')
    await outline.jumpTo(1)
    await chat.settle()
    // scrollMargin 12
    await the(
      near(
        chat.itemTop('vis-impact'),
        parseFloat(await chat.styleOf('content', 'padding-top')) + 12,
      ),
    ).should.be.true()
    await outline.read('bars').should.eql(['false', 'true', 'false', 'false'])
    await outline.attributeOf(outline.entries[1]!, 'aria-current').should.equal('location')
    await a11yAudit()
  })
})
