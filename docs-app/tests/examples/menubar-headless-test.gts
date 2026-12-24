import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { focus, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MenubarHarness, pressKey, the } from '@ember-joinery/test-support'
import MenubarHeadless from 'docs-app/examples/menubar-headless'

module('Example | menubar-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the headless menubar: the arrows between triggers, and between menus', async function () {
    await render(<template><MenubarHeadless /></template>)
    const menubar = new MenubarHarness()
    await menubar.read('menus').should.eql(['File', 'Edit'])
    await focus(menubar.trigger('File'))
    await pressKey('ArrowRight')
    await menubar.read('focusedTrigger').should.equal('Edit')
    await menubar.menu('File').openWithKeyboard()
    await the(menubar.menu('File').items).should.eql(['New Tab', 'New Window', 'Share ›'])
    await a11yAudit()
    await pressKey('ArrowRight')
    await menubar.read('openMenu').should.equal('Edit')
    await menubar.menu('Edit').select('Undo')
    await menubar.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
