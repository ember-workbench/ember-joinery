/* global Keyframe -- a DOM type, which ESLint's browser globals don't list */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  EmptyHarness,
  MessageScrollerHarness,
  SelectHarness,
  the,
} from '@ember-joinery/test-support'
import { chatTiming } from 'docs-app/examples/chat/scripted-chat'
import MessageScrollerAnimation from 'docs-app/examples/message-scroller-animation'

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

module('Example | message-scroller-animation', function (hooks) {
  setupRenderingTest(hooks)
  // The reply streams in at once, with no delay between its words.
  hooks.beforeEach(() => void (chatTiming.scale = 0))
  hooks.afterEach(() => void (chatTiming.scale = 1))

  test("a user's row plays the picked entrance; the reply streams in below without one", async function () {
    const played: Keyframe[][] = []
    const animate = HTMLElement.prototype.animate
    HTMLElement.prototype.animate = function (this: HTMLElement, keyframes, options) {
      played.push(keyframes as Keyframe[])
      return animate.call(this, keyframes, options)
    }
    try {
      await render(<template><MessageScrollerAnimation /></template>)
      await new EmptyHarness().read('exists').should.be.true()
      const preset = new SelectHarness()
      await preset.read('valueText').should.equal('Fade')

      await button('Send Message').click()
      const chat = new MessageScrollerHarness()
      await chat.settle()
      await chat.read('messageIds').should.have.length(2)
      // one entrance, the fade
      await the(played).should.eql([[{ opacity: 0 }, { opacity: 1 }]])

      await preset.select('pop')
      await preset.read('valueText').should.equal('Pop')
      await button('Send Message').click()
      await chat.settle()
      await the(played).should.have.length(2)
      // then the pop
      await the(played[1]![0]!.transform).should.equal('translateY(6px) scale(0.94)')
    } finally {
      HTMLElement.prototype.animate = animate
    }
    await a11yAudit()
  })
})
