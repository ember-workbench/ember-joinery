import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import BubbleVariants from 'docs-app/examples/bubble-variants'
import { ThreadBubble } from 'docs-app/tests/helpers/harnesses/examples/bubble-variants'

/**
 * The audits, but for the destructive bubble's text: upstream draws it `--destructive` on its
 * own 10% tint, under the 4.5:1 WCAG AA asks of its 14px text (the Bubble page's Accessibility
 * notes say so). One audit runs every other rule on it; the other checks the contrast of
 * everything else.
 */
const ALL_BUT_CONTRAST = {
  // The example, not the test's container: at its height the 384px container scrolls, with
  // nothing in it to focus, which a page that shows the example doesn't.
  include: [['#ember-testing']],
  rules: { 'color-contrast': { enabled: false } },
}

const BUT_THE_DESTRUCTIVE_TEXT = {
  include: [['#ember-testing']],
  exclude: [['[data-slot="bubble"][data-variant="destructive"] > [data-slot="bubble-content"]']],
}

module('Example | bubble-variants', function (hooks) {
  setupRenderingTest(hooks)

  test('the seven variants, alternating sides, and a ghost bubble that takes the row', async function () {
    await render(<template><BubbleVariants /></template>)
    const bubbles = ThreadBubble.findAll()
    await the(bubbles.map(bubble => bubble.variant)).should.eql([
      'default',
      'secondary',
      'muted',
      'tinted',
      'outline',
      'destructive',
      'ghost',
    ])
    await the(bubbles.map(bubble => bubble.align)).should.eql([
      'start',
      'end',
      'start',
      'end',
      'start',
      'end',
      'start',
    ])
    await bubbles[0]!.read('text').should.equal('This is the default primary bubble.')
    await bubbles[2]!.read('reactionsLabel').should.equal('Reaction: thumbs up')
    await bubbles[5]!.read('reactionsLabel').should.equal('Reaction: fire')

    const ghost = bubbles[6]!
    // a ghost bubble is as wide as the thread
    await ghost.read('width').should.equal(ghost.threadWidth)
    // up to 80%
    await the(bubbles[0]!.width < ghost.threadWidth * 0.8 + 1).should.be.true()
    // the Markdown's three paragraphs
    await ghost.read('paragraphs').should.have.length(3)
    // space-y-4 between them
    await ghost.styleOf(ghost.paragraphs[0]!, 'margin-bottom').should.equal('16px')
    await ghost.textOf('code').should.equal('code')
    await ghost.styleOf('bold', 'font-weight').should.equal('600')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_DESTRUCTIVE_TEXT, { runOnly: ['color-contrast'] })
  })
})
