import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupDemo from 'docs-app/examples/input-group-demo'

module('Example | input-group-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a search field with an icon before it and a count after', async function () {
    await render(<template><InputGroupDemo /></template>)
    const search = new InputGroupHarness()
    await search.read('placeholder').should.equal('Search...')
    await search.read('aligns').should.eql(['inline-start', 'inline-end'])
    await search.read('icons').should.have.length(1)
    await search.read('addonText', 'inline-end').should.equal('12 results')

    const icon = await search.boxOf(search.addon('inline-start'))
    const input = await search.boxOf('control')
    const count = await search.boxOf(search.addon('inline-end'))
    // icon, input, count
    await the(icon.right <= input.left && input.right <= count.left).should.be.true()
    // max-w-xs
    await search.styleOf('element', 'max-width').should.equal('320px')

    await search.clickAddon('inline-end')
    // pressing an addon focuses the input
    await search.read('isFocused').should.be.true()
    await search.typeIn('dialog')
    await search.read('value').should.equal('dialog')
    await a11yAudit()
  })
})
