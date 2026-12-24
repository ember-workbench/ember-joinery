import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, DropdownMenuHarness, the } from '@ember-joinery/test-support'
import ButtonGroupDemo from 'docs-app/examples/button-group-demo'

module('Example | button-group-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a mail toolbar: three groups, the last joining a button to its menu', async function () {
    await render(<template><ButtonGroupDemo /></template>)
    const toolbar = new ButtonGroupHarness()
    await toolbar.read('groups').should.have.length(3)
    // groups of groups are spaced
    await toolbar.styleOf('element', 'column-gap').should.equal('8px')
    const [snooze, more] = toolbar.groups[2]!.buttons
    await snooze!.read('label').should.equal('Snooze')
    await more!.read('label').should.equal('More Options')

    // The menu's trigger is inside the menu's root, which the group's rules reach through.
    // joined to the menu
    await snooze!.styleOf('element', 'border-top-right-radius').should.equal('0px')
    await snooze!.styleOf('element', 'border-bottom-right-radius').should.equal('0px')
    await more!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    // one border between them
    await more!.styleOf('element', 'border-left-width').should.equal('0px')
    // the end is rounded
    await more!.styleOf('element', 'border-top-right-radius').should.not.equal('0px')

    const menu = new DropdownMenuHarness()
    await menu.read('trigger').should.equal(more!.element)
    await menu.open()
    await menu.read('align').should.equal('end')
    await menu
      .read('items')
      .should.eql([
        'Mark as Read',
        'Archive',
        'Snooze',
        'Add to Calendar',
        'Add to List',
        'Label As...',
        'Trash',
      ])
    await menu.read('variant', 'Trash').should.equal('destructive')

    const label = menu.sub('Label As...')
    await label.open()
    await the(label.items).should.eql(['Personal', 'Work', 'Other'])
    await the(label.isChecked('Personal')).should.be.true()
    await a11yAudit()

    await label.select('Work')
    await menu.open()
    await menu.sub('Label As...').open()
    await the(menu.sub('Label As...').isChecked('Work')).should.be.true()
    await a11yAudit()
  })
})
