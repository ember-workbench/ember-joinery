import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { TableHarness, the } from '@ember-joinery/test-support'
import TableRtl from 'docs-app/examples/table-rtl'

module('Example | table-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the first column on the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><TableRtl /></DirectionProvider>
      </template>,
    )
    const invoices = new TableHarness()
    await invoices.read('caption').should.equal('قائمة بفواتيرك الأخيرة.')
    await invoices.read('columns').should.eql(['الفاتورة', 'الحالة', 'الطريقة', 'المبلغ'])
    await the(invoices.rows[2]).should.eql(['INV003', 'غير مدفوع', 'تحويل بنكي', '$350.00'])
    await invoices.read('footer').should.eql([['المجموع', '$2,500.00']])

    const table = await invoices.boxOf()
    const first = await invoices.boxOf(invoices.cell(0, 0))
    // the invoice column is on the right
    await the(Math.abs(first.right - table.right) < 1).should.be.true()
    // a header cell starts on the right
    await the(await invoices.styleOf(invoices.part('head'), 'text-align')).should.equal('start')
    await a11yAudit()
  })
})
