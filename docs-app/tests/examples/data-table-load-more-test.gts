import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import DataTableLoadMore from 'docs-app/examples/data-table-load-more'

module('Example | data-table-load-more', function (hooks) {
  setupRenderingTest(hooks)

  test('the sentinel at the end of the body loads the next page as it scrolls into view', async function () {
    await render(<template><DataTableLoadMore /></template>)
    const payments = new DataTableHarness('payments')
    await payments.read('columns').should.eql(['Payment', 'Email', 'Amount'])
    // the first page, and no page buttons: the table shows every row it has
    await payments.read('rowCount').should.equal(20)
    await payments.textOf().should.include('Loading more payments…')
    await a11yAudit()

    await payments.scrollToEnd()
    await payments.read('rowCount').should.equal(60)
    await the(payments.column('id').at(-1)).should.equal('PAY-060')
    await payments.textOf().should.include('No more payments.')
    await a11yAudit()
  })
})
