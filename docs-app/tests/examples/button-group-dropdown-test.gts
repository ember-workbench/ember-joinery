import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, DropdownMenuHarness } from '@ember-joinery/test-support'
import ButtonGroupDropdown from 'docs-app/examples/button-group-dropdown'

module('Example | button-group-dropdown', function (hooks) {
  setupRenderingTest(hooks)

  test('a split button: Follow, and a menu of the rest', async function () {
    await render(<template><ButtonGroupDropdown /></template>)
    const [follow, more] = new ButtonGroupHarness().buttons
    await follow!.read('label').should.equal('Follow')
    // joined
    await follow!.styleOf('element', 'border-top-right-radius').should.equal('0px')
    await more!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await more!.styleOf('element', 'border-left-width').should.equal('0px')
    // pl-2!
    await more!.styleOf('element', 'padding-left').should.equal('8px')

    const menu = new DropdownMenuHarness()
    await menu.open()
    // w-44
    await menu.styleOf('content', 'width').should.equal('176px')
    await menu
      .read('items')
      .should.eql([
        'Mute Conversation',
        'Mark as Read',
        'Report Conversation',
        'Block User',
        'Share Conversation',
        'Copy Conversation',
        'Delete Conversation',
      ])
    await menu.read('variant', 'Delete Conversation').should.equal('destructive')
    await a11yAudit()

    await menu.select('Block User')
    await menu.read('isOpen').should.be.false()
    await menu.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
