import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  MessageHarness,
  TraceCollapsibleHarness,
  the,
} from '@ember-joinery/test-support'
import TraceThinking from 'docs-app/examples/trace-thinking'
import { chatTiming } from 'docs-app/examples/trace/scripted-chat'

module('Example | trace-thinking', function (hooks) {
  setupRenderingTest(hooks)

  hooks.beforeEach(() => {
    chatTiming.scale = 0
  })
  hooks.afterEach(() => {
    chatTiming.scale = 1
  })

  test('a reasoning part streams in as a row, then the reply', async function () {
    await render(<template><TraceThinking /></template>)
    // it starts empty
    await the(MessageHarness.findAll()).should.have.length(0)
    const send = new ButtonHarness()
    await send.read('label').should.equal('Send message')
    await send.click()

    const [question, reply] = MessageHarness.findAll()
    await question!.read('text').should.equal('Why is the checkout deploy so slow?')
    const thought = reply!.find(TraceCollapsibleHarness)
    await thought.line.read('title').should.equal('Thought')
    await thought.line.read('isRunning').should.be.false()
    await thought.open()
    await the(
      thought.text.startsWith('The build log shows install and compile finish'),
    ).should.be.true()
    await the(reply!.text.includes('Image optimization is the bottleneck.')).should.be.true()

    await send.read('label').should.equal('Reset')
    await send.click()
    await the(MessageHarness.findAll()).should.have.length(0)
    await a11yAudit()
  })
})
