import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MenubarHarness, pressKey, the } from '@ember-joinery/test-support'
import MenubarDemo from 'docs-app/examples/menubar-demo'

module('Example | menubar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('four menus; the arrows move between them while one is open', async function () {
    await render(<template><MenubarDemo /></template>)
    const menubar = new MenubarHarness()
    await menubar.read('menus').should.eql(['File', 'Edit', 'View', 'Profiles'])
    const file = menubar.menu('File')
    await file.openWithKeyboard()
    await the(file.items).should.eql([
      'New Tab',
      'New Window',
      'New Incognito Window',
      'Share',
      'Print...',
    ])
    await the(file.shortcut('New Tab')).should.equal('⌘T')
    await the(file.isDisabled('New Incognito Window')).should.be.true()
    await the(file.highlighted).should.equal('New Tab')
    await a11yAudit()

    const share = file.sub('Share')
    await share.open()
    await the(share.items).should.eql(['Email link', 'Messages', 'Notes'])
    await menubar.pressEscape()

    await file.openWithKeyboard()
    await pressKey('ArrowRight')
    const edit = menubar.menu('Edit')
    await menubar.read('openMenu').should.equal('Edit')
    await the(edit.items).should.eql(['Undo', 'Redo', 'Find', 'Cut', 'Copy', 'Paste'])
    await edit.sub('Find').openWithKeyboard()
    await the(edit.sub('Find').highlighted).should.equal('Search the web')
    await the(edit.sub('Find').items).should.eql([
      'Search the web',
      'Find...',
      'Find Next',
      'Find Previous',
    ])
    await pressKey('ArrowRight')
    const view = menubar.menu('View')
    // ArrowRight from the submenu’s item
    await menubar.read('openMenu').should.equal('View')
    await the(view.isChecked('Bookmarks Bar')).should.be.false()
    await the(view.isChecked('Full URLs')).should.be.true()
    await the(view.isDisabled('Force Reload')).should.be.true()
    await a11yAudit()

    await menubar.menu('Profiles').hoverTrigger()
    const profiles = menubar.menu('Profiles')
    // the pointer moves to another menu
    await menubar.read('openMenu').should.equal('Profiles')
    await the(profiles.isChecked('Benoit')).should.be.true()
    await a11yAudit()
  })
})
