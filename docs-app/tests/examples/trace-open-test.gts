import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TraceCollapsibleHarness } from '@ember-joinery/test-support'
import TraceOpen from 'docs-app/examples/trace-open'

module('Example | trace-open', function (hooks) {
  setupRenderingTest(hooks)

  test('one row starts open, and a button controls the other', async function () {
    await render(<template><TraceOpen /></template>)
    const [node, pnpm] = TraceCollapsibleHarness.findAll()
    // @defaultOpen
    await node!.read('isOpen').should.be.true()
    await pnpm!.read('isOpen').should.be.false()
    const button = new ButtonHarness()
    await button.read('label').should.equal('Show the pnpm output')
    await button.click()
    // the button opens the controlled row
    await pnpm!.read('isOpen').should.be.true()
    await button.read('label').should.equal('Hide the pnpm output')
    await pnpm!.toggle()
    // and its own trigger closes it, through @onOpenChange
    await pnpm!.read('isOpen').should.be.false()
    await button.read('label').should.equal('Show the pnpm output')
    await a11yAudit()
  })
})
