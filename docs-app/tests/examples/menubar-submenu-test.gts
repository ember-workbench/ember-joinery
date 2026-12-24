import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MenubarHarness, pressKey, the } from '@ember-joinery/test-support'
import MenubarSubmenu from 'docs-app/examples/menubar-submenu'

module('Example | menubar-submenu', function (hooks) {
  setupRenderingTest(hooks)

  test('a submenu in each menu, opened by the arrow pointing into it', async function () {
    await render(<template><MenubarSubmenu /></template>)
    const menubar = new MenubarHarness()
    const file = menubar.menu('File')
    await file.openWithKeyboard()
    await the(file.items).should.eql(['Share', 'Print...'])
    await the(file.highlighted).should.equal('Share')
    await pressKey('ArrowRight')
    const share = file.sub('Share')
    await the(share.isOpen).should.be.true()
    await the(share.items).should.eql(['Email link', 'Messages', 'Notes'])
    await the(share.side).should.equal('right')
    await a11yAudit()
    await pressKey('ArrowLeft')
    await the(share.isOpen).should.be.false()
    await menubar.read('openMenu').should.equal('File')

    await pressKey('ArrowRight')
    await pressKey('ArrowRight')
    // ArrowRight in the submenu opens the next menu
    await menubar.read('openMenu').should.equal('Edit')
    const edit = menubar.menu('Edit')
    await edit.sub('Find').open()
    await the(edit.sub('Find').items).should.eql(['Find...', 'Find Next', 'Find Previous'])
    await a11yAudit()
  })
})
