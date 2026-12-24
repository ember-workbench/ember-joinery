import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  ButtonHarness,
  MarkerHarness,
  MessageScrollerHarness,
  ToasterHarness,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import MessageScrollerLoadHistory from 'docs-app/examples/message-scroller-load-history'

/** The button with this accessible name. */
const button = (label: string) => ButtonHarness.findAll().find(button => button.label === label)!

module('Example | message-scroller-load-history', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('earlier messages load above without moving the reader', async function () {
    // The app renders its Toaster once, in its application template; a test renders its own.
    await render(
      <template>
        <MessageScrollerLoadHistory />
        <Toaster />
      </template>,
    )
    const chat = new MessageScrollerHarness()
    await chat.settle()
    // the last five messages
    await chat.read('messageIds').should.have.length(5)
    await new MarkerHarness().read('text').should.equal('End of Conversation')
    await chat.read('isAtEnd').should.be.true()

    const [first] = chat.visibleIds
    const before = chat.itemTop(first!)
    await button('Load History').click()
    await chat.settle()
    // all ten
    await chat.read('messageIds').should.have.length(10)
    // the reader stayed on their row
    await the(Math.abs(chat.itemTop(first!) - before) <= 1).should.be.true()
    await new ToasterHarness().toast().read('title').should.equal('History loaded')
    await button('History Loaded').read('isDisabled').should.be.true()

    await button('Reset loaded messages').click()
    await chat.settle()
    await chat.read('messageIds').should.have.length(5)
    await a11yAudit()
  })
})
