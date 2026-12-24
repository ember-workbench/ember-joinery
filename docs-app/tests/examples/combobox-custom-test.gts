import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness, ItemHarness, the } from '@ember-joinery/test-support'
import ComboboxCustom from 'docs-app/examples/combobox-custom'

module('Example | combobox-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('each country is an Item, filtered and chosen by its label', async function () {
    await render(<template><ComboboxCustom /></template>)
    const combobox = new ComboboxHarness()
    await combobox.read('placeholder').should.equal('Search countries...')
    await combobox.open()
    // every country but the placeholder row
    await combobox.read('items').should.have.length(19)
    await the(combobox.items[0]).should.equal('Argentina')

    const first = new ItemHarness({ within: combobox.content! })
    await first.read('size').should.equal('xs')
    await first.read('title').should.equal('Argentina')
    await first.read('description').should.equal('South America (ar)')
    await a11yAudit()

    await combobox.type('ken')
    await combobox.read('items').should.eql(['Kenya'])
    await combobox.pressKey('ArrowDown')
    await combobox.pressKey('Enter')
    await combobox.read('inputValue').should.equal('Kenya')
    await combobox.read('isOpen').should.be.false()

    await combobox.type('zzz')
    await combobox.read('isEmpty').should.be.true()
    await combobox.read('emptyText').should.equal('No countries found.')
    await a11yAudit()
  })
})
