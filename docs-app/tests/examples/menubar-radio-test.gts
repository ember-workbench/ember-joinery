import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MenubarHarness, the } from '@ember-joinery/test-support'
import MenubarRadio from 'docs-app/examples/menubar-radio'

module('Example | menubar-radio', function (hooks) {
  setupRenderingTest(hooks)

  test('a radio group in each menu: choosing one checks it', async function () {
    await render(<template><MenubarRadio /></template>)
    const menubar = new MenubarHarness()
    const profiles = menubar.menu('Profiles')
    await profiles.open()
    await the(profiles.role('Andy')).should.equal('menuitemradio')
    await the(profiles.isChecked('Benoit')).should.be.true()
    await a11yAudit()
    await profiles.select('Luis')
    await the(profiles.isOpen).should.be.false()
    await profiles.open()
    await the(profiles.isChecked('Luis')).should.be.true()
    await the(profiles.isChecked('Benoit')).should.be.false()

    const theme = menubar.menu('Theme')
    await theme.hoverTrigger()
    await the(theme.isChecked('System')).should.be.true()
    await theme.select('Dark')
    await theme.open()
    await the(theme.isChecked('Dark')).should.be.true()
    await a11yAudit()
  })
})
