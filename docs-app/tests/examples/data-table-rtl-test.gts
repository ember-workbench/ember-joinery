import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, the } from '@ember-joinery/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import DataTableRtl from 'docs-app/examples/data-table-rtl'

module('Example | data-table-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left: the columns run from the right', async function () {
    await render(
      <template>
        <div dir="rtl"><DataTableRtl /></div>
      </template>,
    )
    const payments = new DataTableHarness()
    await payments
      .read('columns')
      .should.eql(['', 'الحالة', 'البريد الإلكتروني', 'المبلغ', 'الإجراءات'])
    await payments
      .read('column', 'status')
      .should.eql(['ناجح', 'ناجح', 'قيد المعالجة', 'ناجح', 'فشل'])
    const amount = new Intl.NumberFormat('ar-SA', { style: 'currency', currency: 'USD' })
    // in Arabic numerals
    await the(payments.column('amount')[0]).should.equal(amount.format(316).replace(/\s+/g, ' '))
    const [first, , , , last] = payments.columnHeads
    // select all is at the right, the actions at the left
    const firstBox = await payments.boxOf(first!)
    const lastBox = await payments.boxOf(last!)
    await the(firstBox.left > lastBox.left).should.be.true()
    await payments.selectAll!.read('label').should.equal('تحديد الكل')
    await payments.rowCheckbox(0)!.read('label').should.equal('تحديد الصف')
    await payments.textOf().should.include('0 من 5 صف(وف) محدد.')

    await payments.sort('البريد الإلكتروني')
    await payments.read('sortOf', 'email').should.equal('ascending')
    await payments.filter('nobody')
    await payments.read('emptyText').should.equal('لا توجد نتائج.')
    await payments.filter('')

    await payments.columnOptions().should.eql(['status', 'email', 'amount'])
    // at the trigger’s inline start
    await payments.viewOptions.read('align').should.equal('start')
    await payments.viewOptions.attributeOf('content', 'data-lang').should.equal('ar')
    await payments.viewOptions.close()

    const actions = new DropdownMenuHarness({ within: payments.cell(0, 'actions') })
    await actions.open()
    await actions.read('items').should.eql(['نسخ معرف الدفع', 'عرض العميل', 'عرض تفاصيل الدفع'])
    await actions.read('separators').should.equal(1)
    await a11yAudit()
  })
})
