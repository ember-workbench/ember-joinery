import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import PortalElement from 'docs-app/examples/portal-element'
import { PortalElementHarness } from 'docs-app/tests/helpers/harnesses/examples/portal-element'

module('Example | portal-element', function (hooks) {
  setupRenderingTest(hooks)

  test('the content renders in the element, wherever that is', async function () {
    await render(
      <template>
        <div data-test-jn="portal-element"><PortalElement /></div>
      </template>,
    )
    const example = new PortalElementHarness()
    // not where the portal is
    await example.textOf('origin').should.not.include('content')
    // but in the element
    await example.tagNameOf('target').should.equal('div')
    await example.textOf('target').should.equal('content')
    await a11yAudit()
  })
})
