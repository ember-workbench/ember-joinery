import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import DropdownMenuRtl from 'docs-app/examples/dropdown-menu-rtl'

module('Example | dropdown-menu-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left: submenus open to the left, by ArrowLeft', async function () {
    await render(
      <template>
        <div dir="rtl"><DropdownMenuRtl /></div>
      </template>,
    )
    const menu = new DropdownMenuHarness()
    await menu.openWithKeyboard()
    await menu.read('labels').should.eql(['الفريق', 'عرض', 'الموضع'])
    await menu.read('highlighted').should.equal('الحساب')
    await pressKey('ArrowLeft')
    const account = menu.sub('الحساب')
    await the(account.isOpen).should.be.true()
    await the(account.side).should.equal('left')
    await the(account.items).should.eql(['الملف الشخصي', 'الفوترة', 'الإعدادات'])
    await pressKey('ArrowRight')
    await the(account.isOpen).should.be.false()
    await menu.read('isChecked', 'شريط الحالة').should.be.true()
    await menu.read('isChecked', 'أسفل').should.be.true()
    await menu.read('variant', 'تسجيل الخروج').should.equal('destructive')
    await a11yAudit()
  })
})
