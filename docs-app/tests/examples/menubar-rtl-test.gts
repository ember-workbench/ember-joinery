import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MenubarHarness, pressKey, the } from '@ember-joinery/test-support'
import MenubarRtl from 'docs-app/examples/menubar-rtl'

module('Example | menubar-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left: ArrowLeft opens the next menu, and submenus open to the left', async function () {
    await render(
      <template>
        <div dir="rtl"><MenubarRtl /></div>
      </template>,
    )
    const menubar = new MenubarHarness()
    await menubar.read('menus').should.eql(['ملف', 'تعديل', 'عرض', 'الملفات الشخصية'])
    const file = menubar.menu('ملف')
    await file.openWithKeyboard()
    await the(file.highlighted).should.equal('علامة تبويب جديدة')
    const share = file.sub('مشاركة')
    await share.openWithKeyboard()
    await the(share.isOpen).should.be.true()
    await the(share.side).should.equal('left')
    await a11yAudit()
    await pressKey('ArrowRight')
    // ArrowRight closes the submenu
    await the(share.isOpen).should.be.false()
    await pressKey('ArrowLeft')
    await pressKey('ArrowLeft')
    // ArrowLeft moves on to the next menu
    await menubar.read('openMenu').should.equal('تعديل')
    await pressKey('ArrowLeft')
    await pressKey('ArrowLeft')
    const profiles = menubar.menu('الملفات الشخصية')
    await menubar.read('openMenu').should.equal('الملفات الشخصية')
    await the(profiles.isChecked('Benoit')).should.be.true()
    await profiles.select('Andy')
    await profiles.open()
    await the(profiles.isChecked('Andy')).should.be.true()
    await a11yAudit()
  })
})
