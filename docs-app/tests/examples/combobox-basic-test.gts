import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxBasic from 'docs-app/examples/combobox-basic'

module('Example | combobox-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('typing filters the frameworks, and Enter chooses the highlighted one', async function () {
    await render(<template><ComboboxBasic /></template>)
    const combobox = new ComboboxHarness()
    await combobox.read('placeholder').should.equal('Select a framework')
    await combobox.read('label').should.equal('Select a framework')
    await combobox.read('isOpen').should.be.false()

    await combobox.open()
    await combobox.read('isShown').should.be.true()
    await combobox.read('items').should.eql(['Next.js', 'SvelteKit', 'Nuxt.js', 'Remix', 'Astro'])
    await a11yAudit()

    await combobox.type('n')
    await combobox.read('items').should.eql(['Next.js', 'Nuxt.js'])
    await combobox.type('u')
    await combobox.read('items').should.eql(['Nuxt.js'])
    await combobox.pressKey('ArrowDown')
    await combobox.read('highlighted').should.equal('Nuxt.js')
    await combobox.pressKey('Enter')
    await combobox.read('isOpen').should.be.false()
    await combobox.read('inputValue').should.equal('Nuxt.js')

    await combobox.type('zz')
    await combobox.read('isEmpty').should.be.true()
    await combobox.read('emptyText').should.equal('No items found.')
    await a11yAudit()
  })
})
