import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxMultiple from 'docs-app/examples/combobox-multiple'

module('Example | combobox-multiple', function (hooks) {
  setupRenderingTest(hooks)

  test('frameworks pile up as chips, and come off with their buttons or Backspace', async function () {
    await render(<template><ComboboxMultiple /></template>)
    const combobox = new ComboboxHarness()
    // it starts with the first
    await combobox.read('chips').should.eql(['Next.js'])

    await combobox.type('sv')
    await combobox.read('items').should.eql(['SvelteKit'])
    // autoHighlight
    await combobox.read('highlighted').should.equal('SvelteKit')
    await combobox.pressKey('Enter')
    await combobox.read('chips').should.eql(['Next.js', 'SvelteKit'])
    // the query clears
    await combobox.read('inputValue').should.equal('')

    await combobox.open()
    await combobox.attributeOf('content', 'data-chips').should.equal('true')
    await combobox.read('isItemSelected', 'Next.js').should.be.true()
    await combobox.pressItem('Astro')
    await combobox.read('chips').should.eql(['Next.js', 'SvelteKit', 'Astro'])
    await a11yAudit()

    await combobox.removeChip('SvelteKit')
    await combobox.read('chips').should.eql(['Next.js', 'Astro'])
    await combobox.focus()
    await combobox.pressKey('Backspace')
    await combobox.read('chips').should.eql(['Next.js'])
    await a11yAudit()
  })
})
