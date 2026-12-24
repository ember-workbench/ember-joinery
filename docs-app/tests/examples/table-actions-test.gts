import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DropdownMenuHarness, TableHarness, the } from '@ember-joinery/test-support'
import TableActions from 'docs-app/examples/table-actions'

module('Example | table-actions', function (hooks) {
  setupRenderingTest(hooks)

  test('each product has a menu of actions at the row’s end', async function () {
    await render(<template><TableActions /></template>)
    const table = new TableHarness()
    await table.read('columns').should.eql(['Product', 'Price', 'Actions'])
    await table
      .read('column', 'Product')
      .should.eql(['Wireless Mouse', 'Mechanical Keyboard', 'USB-C Hub'])
    await table.read('column', 'Price').should.eql(['$29.99', '$129.99', '$49.99'])

    const menus = DropdownMenuHarness.findAll()
    // one per row
    await the(menus).should.have.length(3)
    const [, keyboard] = menus
    const button = new ButtonHarness({ within: table.cell(1, 'Actions') })
    await button.read('label').should.equal('Open menu')
    await button.read('size').should.equal('icon')
    await keyboard!.read('trigger').should.equal(button.element)
    await a11yAudit()

    await keyboard!.open()
    await keyboard!.read('items').should.eql(['Edit', 'Duplicate', 'Delete'])
    await keyboard!.read('align').should.equal('end')
    await keyboard!.read('variant', 'Delete').should.equal('destructive')
    await a11yAudit()
  })
})
