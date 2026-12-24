import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, the } from '@ember-joinery/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import DataTableUpstream from 'docs-app/examples/data-table-upstream'

module('Example | data-table-upstream', function (hooks) {
  setupRenderingTest(hooks)

  test('payments: filter, sort, select, hide columns and page through them', async function () {
    await render(<template><DataTableUpstream /></template>)
    const payments = new DataTableHarness()

    await payments.read('columns').should.eql(['', 'Status', 'Email', 'Amount', 'Actions'])
    await payments.read('columnIds').should.eql(['select', 'status', 'email', 'amount', 'actions'])
    await payments
      .read('column', 'status')
      .should.eql(['success', 'success', 'processing', 'success', 'failed'])
    await payments
      .read('column', 'amount')
      .should.eql(['$316.00', '$242.00', '$837.00', '$874.00', '$721.00'])
    await the(payments.filterInput('email').placeholder).should.equal('Filter emails...')
    // five payments: one page
    await payments.read('canPreviousPage').should.be.false()
    await payments.read('canNextPage').should.be.false()
    await a11yAudit()

    await payments.filter('ken')
    await payments.read('column', 'email').should.eql(['ken99@example.com'])
    await payments.filter('nobody')
    await payments.read('emptyText').should.equal('No results.')
    await payments.filter('')

    await payments.sort('email')
    await payments.read('sortOf', 'email').should.equal('ascending')
    await payments
      .read('column', 'email')
      .should.eql([
        'Abe45@example.com',
        'carmella@example.com',
        'ken99@example.com',
        'Monserrat44@example.com',
        'Silas22@example.com',
      ])
    await payments.sort('email')
    await payments.read('sortOf', 'email').should.equal('descending')

    await payments.toggleRow(0)
    await payments.read('selectedRows').should.eql([0])
    await payments.selectAll!.read('state').should.equal('indeterminate')
    await payments.textOf().should.include('1 of 5 row(s) selected.')
    await payments.toggleAll()
    await payments.read('selectedRows').should.eql([0, 1, 2, 3, 4])
    await payments.textOf().should.include('5 of 5 row(s) selected.')

    await payments.columnOptions().should.eql(['status', 'email', 'amount'])
    await payments.viewOptions.close()
    await payments.toggleColumn('amount')
    await payments.read('isColumnShown', 'amount').should.be.false()
    await a11yAudit()
  })

  test('each row’s actions are a menu, at the row’s end', async function () {
    await render(<template><DataTableUpstream /></template>)
    const payments = new DataTableHarness()
    const actions = new DropdownMenuHarness({ within: payments.cell(0, 'actions') })
    await actions.textOf('trigger').should.equal('Open menu')
    await actions.attributeOf('trigger', 'data-size').should.equal('icon-xs')
    await actions.open()
    await actions.read('labels').should.eql(['Actions'])
    await actions
      .read('items')
      .should.eql(['Copy payment ID', 'View customer', 'View payment details'])
    await actions.read('align').should.equal('end')
    await a11yAudit()
  })
})
