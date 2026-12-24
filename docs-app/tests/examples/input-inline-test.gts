import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, FieldHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputInline from 'docs-app/examples/input-inline'

module('Example | input-inline', function (hooks) {
  setupRenderingTest(hooks)

  test('a search input and its button on one row', async function () {
    await render(<template><InputInline /></template>)
    const field = new FieldHarness()
    const search = field.find(InputHarness)
    const button = field.find(ButtonHarness)

    await search.read('type').should.equal('search')
    await search.read('label').should.equal('Search')
    await button.read('text').should.equal('Search')
    // side by side
    await the(Math.round((await search.boxOf()).top)).should.equal(
      Math.round((await button.boxOf()).top),
    )
    await search.fillIn('shadcn')
    await search.read('value').should.equal('shadcn')
    await a11yAudit()
  })
})
