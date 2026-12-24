import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  BubbleHarness,
  ButtonHarness,
  MessageHarness,
  TraceCollapsibleHarness,
  TraceHarness,
  the,
} from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import TraceDemo from 'docs-app/examples/trace-demo'
import { chatTiming } from 'docs-app/examples/trace/scripted-chat'

module('Example | trace-demo', function (hooks) {
  setupRenderingTest(hooks)

  // The stream runs at once here; settled() waits for it either way.
  hooks.beforeEach(() => {
    chatTiming.scale = 0
  })
  hooks.afterEach(() => {
    chatTiming.scale = 1
  })

  test('a reply that reasoned, ran tools and cited sources, replayed', async function () {
    await render(<template><TraceDemo /></template>)
    const [question, reply] = MessageHarness.findAll()
    await question!.read('align').should.equal('end')
    await question!
      .find(BubbleHarness)
      .read('text')
      .should.equal('Why does pnpm install fail in CI?')

    const trace = reply!.find(TraceHarness)
    await the(trace.titles.slice(0, 5)).should.eql([
      'Thought for 5s',
      'Ran pnpm --version',
      'Ran git diff --stat HEAD~1 -- package.json pnpm-lock.yaml',
      'Failed to run pnpm install --frozen-lockfile',
      'Used 2 sources',
    ])
    const [thought, version, diff, install, sources] = trace.collapsibles
    // the thought is closed once it is done
    await thought!.read('isOpen').should.be.false()
    await version!.read('isOpen').should.be.false()
    // the third row starts open, as upstream does
    await diff!.read('isOpen').should.be.true()
    await install!.line.read('isError').should.be.true()
    await install!.open()
    await install!.find(CodeBlockHarness).read('variant').should.equal('destructive')
    await sources!.open()
    await sources!
      .find(TraceHarness)
      .lines[0]!.read('title')
      .should.equal('pnpm install | pnpm.io (opens in a new tab)')
    await the(
      reply!.text.includes('Run pnpm install locally and commit the lockfile.'),
    ).should.be.true()

    const replay = new ButtonHarness()
    await replay.read('label').should.equal('Replay')
    await replay.click()
    const [, replayed] = MessageHarness.findAll()
    const again = replayed!.find(TraceHarness)
    // the reply streams back in, row by row
    await again.read('collapsibles').should.have.length(5)
    // and nothing runs once it is done
    await the(again.lines.some(line => line.isRunning)).should.be.false()
    await new TraceCollapsibleHarness({ within: replayed!, index: 2 })
      .read('isOpen')
      .should.be.true()
    await a11yAudit()
  })
})
