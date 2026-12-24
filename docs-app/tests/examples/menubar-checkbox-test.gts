import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MenubarHarness, the } from '@ember-joinery/test-support'
import MenubarCheckbox from 'docs-app/examples/menubar-checkbox'

module('Example | menubar-checkbox', function (hooks) {
  setupRenderingTest(hooks)

  test('checkbox items, as upstream’s: checked as they start', async function () {
    await render(<template><MenubarCheckbox /></template>)
    const menubar = new MenubarHarness()
    const view = menubar.menu('View')
    await view.open()
    await the(view.role('Always Show Bookmarks Bar')).should.equal('menuitemcheckbox')
    await the(view.isChecked('Always Show Bookmarks Bar')).should.be.false()
    await the(view.isChecked('Always Show Full URLs')).should.be.true()
    await the(view.shortcut('Reload')).should.equal('⌘R')
    await the(view.isDisabled('Force Reload')).should.be.true()
    await a11yAudit()

    const format = menubar.menu('Format')
    await format.hoverTrigger()
    await the(format.isOpen).should.be.true()
    await the(format.items).should.eql(['Strikethrough', 'Code', 'Superscript'])
    await the(format.isChecked('Strikethrough')).should.be.true()
    await a11yAudit()
  })
})
