import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness, MenubarHarness, the } from '@ember-joinery/test-support'
import MenubarIcons from 'docs-app/examples/menubar-icons'

module('Example | menubar-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('items with icons, and a destructive one', async function () {
    await render(<template><MenubarIcons /></template>)
    const menubar = new MenubarHarness()
    const file = menubar.menu('File')
    await file.open()
    await the(file.items).should.eql(['New File', 'Open Folder', 'Save'])
    await the(file.shortcut('Save')).should.equal('⌘S')
    const icon = new IconHarness({ within: file.item('New File') })
    // its icon is hidden from assistive technology
    await icon.read('isDecorative').should.be.true()
    await a11yAudit()

    const more = menubar.menu('More')
    await more.hoverTrigger()
    await the(more.items).should.eql(['Settings', 'Help', 'Delete'])
    await the(more.variant('Delete')).should.equal('destructive')
    await a11yAudit()
  })
})
