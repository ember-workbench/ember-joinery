import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenuHarness } from '@ember-joinery/test-support'
import ContextMenuRadio from 'docs-app/examples/context-menu-radio'

module('Example | context-menu-radio', function (hooks) {
  setupRenderingTest(hooks)

  test('a person and a theme, one of each checked', async function () {
    await render(<template><ContextMenuRadio /></template>)
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu.read('labels').should.eql(['People', 'Theme'])
    await menu.read('items').should.eql(['Pedro Duarte', 'Colm Tuite', 'Light', 'Dark', 'System'])
    await menu.read('isChecked', 'Pedro Duarte').should.be.true()
    await menu.read('isChecked', 'Light').should.be.true()
    await a11yAudit()
    await menu.select('System')
    await menu.open()
    await menu.read('isChecked', 'System').should.be.true()
    await menu.read('isChecked', 'Light').should.be.false()
    // the other group is unchanged
    await menu.read('isChecked', 'Pedro Duarte').should.be.true()
    await a11yAudit()
  })
})
