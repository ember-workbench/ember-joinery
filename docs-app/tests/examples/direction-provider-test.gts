import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import DirectionProviderExample from 'docs-app/examples/direction-provider'
import { DirectionExampleHarness } from 'docs-app/tests/helpers/harnesses/examples/direction-provider'

module('Example | direction-provider', function (hooks) {
  setupRenderingTest(hooks)

  test('content inside reads the provider’s direction from the document', async function () {
    await render(<template><DirectionProviderExample /></template>)
    const example = new DirectionExampleHarness()
    await example.card.read('layout').should.equal('rtl')
    await example.card.readDirection().should.equal('rtl')

    await example.switchDirection()
    await example.card.read('layout').should.equal('ltr')
    await example.card.readDirection().should.equal('ltr')
    await a11yAudit()
  })
})
