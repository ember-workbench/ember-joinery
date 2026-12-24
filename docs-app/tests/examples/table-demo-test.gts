import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TableHarness, the } from '@ember-joinery/test-support'
import TableDemo from 'docs-app/examples/table-demo'

module('Example | table-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('seven invoices, a total, and a caption', async function () {
    await render(<template><TableDemo /></template>)
    const invoices = new TableHarness()

    await invoices.read('caption').should.equal('A list of your recent invoices.')
    await invoices.read('columns').should.eql(['Invoice', 'Status', 'Method', 'Amount'])
    await invoices.read('rowCount').should.equal(7)
    await the(invoices.rows[0]).should.eql(['INV001', 'Paid', 'Credit Card', '$250.00'])
    await invoices
      .read('column', 'Status')
      .should.eql(['Paid', 'Pending', 'Unpaid', 'Paid', 'Paid', 'Pending', 'Unpaid'])
    await invoices.read('footer').should.eql([['Total', '$2,500.00']])
    // text-right
    await the(await invoices.styleOf(invoices.cell(0, 'Amount'), 'text-align')).should.equal(
      'right',
    )
    // font-medium
    await the(await invoices.styleOf(invoices.cell(0, 0), 'font-weight')).should.equal('500')
    await a11yAudit()
  })
})
