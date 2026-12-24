import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, DropdownMenuHarness, the } from '@ember-joinery/test-support'
import ButtonGroupRtl from 'docs-app/examples/button-group-rtl'

module('Example | button-group-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('the mail toolbar right to left: the menu joins the group on its left', async function () {
    await render(
      <template>
        <div dir="rtl"><ButtonGroupRtl /></div>
      </template>,
    )
    const toolbar = new ButtonGroupHarness()
    const [snooze, more] = toolbar.groups[2]!.buttons
    await snooze!.read('label').should.equal('تأجيل')
    // Right to left, the inline end is the left.
    // joined to the menu
    await snooze!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await more!.styleOf('element', 'border-top-right-radius').should.equal('0px')
    // one border between them
    await more!.styleOf('element', 'border-right-width').should.equal('0px')
    // the end is rounded
    await more!.styleOf('element', 'border-top-left-radius').should.not.equal('0px')

    const menu = new DropdownMenuHarness()
    await menu.open()
    await menu.attributeOf('content', 'data-lang').should.equal('ar')
    await the(menu.items[0]).should.equal('وضع علامة كمقروء')
    const label = menu.sub('تصنيف كـ...')
    await label.openWithKeyboard()
    // the arrow toward the inline end, ArrowLeft, opens it
    await the(label.isOpen).should.be.true()
    await the(label.isChecked('شخصي')).should.be.true()
    await a11yAudit()
  })
})
