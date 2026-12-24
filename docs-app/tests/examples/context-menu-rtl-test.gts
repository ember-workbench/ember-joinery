import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import ContextMenuRtl from 'docs-app/examples/context-menu-rtl'

module('Example | context-menu-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left, with its submenus on the left', async function () {
    await render(
      <template>
        <div dir="rtl"><ContextMenuRtl /></div>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu
      .read('items')
      .should.eql([
        'التنقل',
        'المزيد من الأدوات',
        'إظهار الإشارات المرجعية',
        'إظهار عناوين URL الكاملة',
        'Pedro Duarte',
        'Colm Tuite',
      ])
    await menu.read('isChecked', 'إظهار الإشارات المرجعية').should.be.true()
    await menu.read('isChecked', 'Pedro Duarte').should.be.true()
    await pressKey('ArrowDown')
    await pressKey('ArrowLeft')
    const navigation = menu.sub('التنقل')
    await the(navigation.isOpen).should.be.true()
    await the(navigation.side).should.equal('left')
    await the(navigation.items).should.eql(['رجوع', 'تقدم', 'إعادة تحميل'])
    await the(navigation.isDisabled('تقدم')).should.be.true()
    await a11yAudit()
    await menu.select('Colm Tuite')
    await menu.open()
    await menu.read('isChecked', 'Colm Tuite').should.be.true()
    await a11yAudit()
  })
})
