import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness } from '@ember-joinery/test-support'
import DropdownMenuDestructive from 'docs-app/examples/dropdown-menu-destructive'
import { Menu } from 'docs-app/tests/helpers/harnesses/examples/dropdown-menu-destructive'

module('Example | dropdown-menu-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('Delete is set apart, in the destructive colour', async function () {
    await render(<template><DropdownMenuDestructive /></template>)
    const menu = new Menu()
    await new ButtonHarness().read('label').should.equal('Actions')
    await menu.open()
    await menu.read('items').should.eql(['Edit', 'Share', 'Delete'])
    await menu.read('separators').should.equal(1)
    await menu.read('variant', 'Delete').should.equal('destructive')
    const destructive = await menu.read('token', '--destructive')
    await menu.styleOf(menu.item('Delete'), 'color').should.equal(destructive)
    await menu.read('variant', 'Edit').should.equal('default')
    await a11yAudit()
  })
})
