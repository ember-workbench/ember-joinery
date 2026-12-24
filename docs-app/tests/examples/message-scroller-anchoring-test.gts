import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  EmptyHarness,
  MessageScrollerHarness,
  ToggleGroupHarness,
  the,
} from '@ember-joinery/test-support'
import MessageScrollerAnchoring from 'docs-app/examples/message-scroller-anchoring'

/** Two positions within a pixel: the test container's scale rounds a scroll to its pixels. */
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 1

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

module('Example | message-scroller-anchoring', function (hooks) {
  setupRenderingTest(hooks)

  test('the selected role anchors each new turn near the top', async function () {
    await render(<template><MessageScrollerAnchoring /></template>)
    await new EmptyHarness().read('exists').should.be.true()
    const roles = new ToggleGroupHarness()
    await roles.read('value').should.eql(['user'])

    for (let i = 0; i < 4; i++) await button('Send Message').click()
    const chat = new MessageScrollerHarness()
    await chat.settle()
    await chat
      .read('messageIds')
      .should.eql(['anchor-1-user', 'anchor-1-assistant', 'anchor-2-user', 'anchor-2-assistant'])
    await chat.read('anchorIds').should.eql(['anchor-1-user', 'anchor-2-user'])
    const padding = parseFloat(await chat.styleOf('content', 'padding-top'))
    await the(near(chat.itemTop('anchor-2-user'), padding + 64)).should.be.true()

    await roles.toggle('assistant')
    // switching the role starts over
    await new EmptyHarness().read('exists').should.be.true()
    for (let i = 0; i < 4; i++) await button('Send Message').click()
    await chat.settle()
    await chat.read('anchorIds').should.eql(['anchor-1-assistant', 'anchor-2-assistant'])

    await button('Reset anchored turns').click()
    await new EmptyHarness().read('exists').should.be.true()
    await button('Reset anchored turns').read('isDisabled').should.be.true()
    await a11yAudit()
  })
})
