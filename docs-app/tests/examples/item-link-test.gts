import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ItemHarness, tab } from '@ember-joinery/test-support'
import ItemLink from 'docs-app/examples/item-link'

module('Example | item-link', function (hooks) {
  setupRenderingTest(hooks)

  test('two items that are links, one opening a new tab', async function () {
    await render(<template><ItemLink /></template>)
    const [docs, external] = ItemHarness.findAll()
    await docs!.read('isLink').should.be.true()
    await docs!.read('title').should.equal('Visit our documentation')
    await docs!.read('variant').should.equal('default')

    await external!.read('isLink').should.be.true()
    await external!.read('variant').should.equal('outline')
    await external!.attributeOf('element', 'target').should.equal('_blank')
    await external!.attributeOf('element', 'rel').should.equal('noopener noreferrer')

    await docs!.focus()
    await tab()
    // Tab moves from one link to the next
    await external!.read('isFocused').should.be.true()
    await a11yAudit()
  })
})
