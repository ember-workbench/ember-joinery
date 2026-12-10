import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import DomContextIndependent from 'docs-app/examples/dom-context-independent'
import { StoreHarness } from 'docs-app/tests/helpers/harnesses/examples/dom-context-independent'

module('Example | dom-context-independent', function (hooks) {
  setupRenderingTest(hooks)

  test('each consumer reads its own nearest provider of the key', async function () {
    await render(<template><DomContextIndependent /></template>)
    const incrementer = new StoreHarness('incrementer')
    const doubler = new StoreHarness('doubler')
    await the([incrementer.count, doubler.count]).should.eql([2, 2])

    await incrementer.act()
    await incrementer.act()
    // the doubler is untouched
    await the([incrementer.count, doubler.count]).should.eql([4, 2])

    await doubler.act()
    await doubler.act()
    await doubler.act()
    // and the other way round
    await the([incrementer.count, doubler.count]).should.eql([4, 16])
    await a11yAudit()
  })
})
