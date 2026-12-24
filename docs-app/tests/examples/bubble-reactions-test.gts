import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  BubbleHarness,
  ButtonHarness,
  ToasterHarness,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import BubbleReactions from 'docs-app/examples/bubble-reactions'

/** The audits, but for the destructive bubble's text (see bubble-variants-test.gts). */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_DESTRUCTIVE_TEXT = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="bubble"][data-variant="destructive"] > [data-slot="bubble-content"]']],
}

module('Example | bubble-reactions', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('reactions on either edge and end, and a quick action that runs', async function () {
    // The app renders its Toaster once, in its application template; a test renders its own.
    await render(
      <template>
        <BubbleReactions />
        <Toaster />
      </template>,
    )
    const [tests, bold, passed, confirm] = BubbleHarness.findAll()

    await tests!.read('reactionsLabel').should.equal('Reactions: thumbs up, surprised')
    await the([tests!.reactionsSide, tests!.reactionsAlign]).should.eql(['bottom', 'start'])
    await bold!.read('reactionsLabel').should.equal('Reactions: eyes, rocket, and 2 more')
    await the([bold!.reactionsSide, bold!.reactionsAlign]).should.eql(['bottom', 'end'])
    await passed!.read('reactionsLabel').should.equal('Reactions: party popper, clapping hands')
    await the([passed!.reactionsSide, passed!.reactionsAlign]).should.eql(['top', 'start'])
    const top = await passed!.boxOf('reactions')
    const bubble = await passed!.boxOf()
    // side="top": above the top edge
    await the(top.top < bubble.top).should.be.true()

    await confirm!.read('variant').should.equal('destructive')
    const run = confirm!.find(ButtonHarness)
    await run.read('label').should.equal('Yes, run it')
    await run.click()
    const toast = new ToasterHarness().toast()
    await toast.read('title').should.equal('You clicked yes, running command...')
    await toast.read('type').should.equal('success')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_DESTRUCTIVE_TEXT, { runOnly: ['color-contrast'] })
  })
})
