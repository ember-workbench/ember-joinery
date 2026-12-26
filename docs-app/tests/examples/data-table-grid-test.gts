import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ember } from '@harnessed-ts/ember'
import { GridHarness } from '@ember-lattice/test-support'
import DataTableGrid from 'docs-app/examples/data-table-grid'

module('Example | data-table-grid', function (hooks) {
  setupRenderingTest(hooks)

  test('the payments in a LatticeGrid: sort by a header, select a row', async function (assert) {
    await render(<template><DataTableGrid /></template>)
    const grid = GridHarness.named(ember(), 'Payments')
    assert.strictEqual(await grid.rowCount(), 5)
    assert.strictEqual(await grid.cell(0, 'amount').text(), '$316.00')

    await grid.header('Email').toggleSort()
    assert.strictEqual(await grid.header('Email').sort(), 'ascending')
    assert.strictEqual(await grid.cell(0, 'email').text(), 'Abe45@example.com')

    await grid.toggleRowSelection(0)
    assert.true(await grid.cell(0, 'email').isSelected())
    await a11yAudit()
  })
})
