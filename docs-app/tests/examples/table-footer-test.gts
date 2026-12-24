import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TableHarness, the } from '@ember-joinery/test-support'
import TableFooter from 'docs-app/examples/table-footer'

module('Example | table-footer', function (hooks) {
  setupRenderingTest(hooks)

  test('three invoices over a footer with the total', async function () {
    await render(<template><TableFooter /></template>)
    const invoices = new TableHarness()

    await invoices.read('column', 'Invoice').should.eql(['INV001', 'INV002', 'INV003'])
    await invoices.read('footer').should.eql([['Total', '$2,500.00']])
    const total = invoices.table.tFoot!.rows[0]!.cells[0]!
    // Total spans three columns
    await the(total.colSpan).should.equal(3)
    // the footer is medium weight
    await the(await invoices.styleOf(invoices.part('footer'), 'font-weight')).should.equal('500')
    await a11yAudit()
  })
})
