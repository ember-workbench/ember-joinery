import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, KbdHarness, TooltipHarness, child } from '@ember-joinery/test-support'
import TooltipKeyboard from 'docs-app/examples/tooltip-keyboard'

/** The save button's tooltip: a page object, with the key it shows declared. */
class SaveTooltip extends TooltipHarness {
  @child(KbdHarness) declare shortcut: KbdHarness
}

module('Example | tooltip-keyboard', function (hooks) {
  setupRenderingTest(hooks)

  test('an icon button’s tooltip shows its keyboard shortcut', async function () {
    await render(<template><TooltipKeyboard /></template>)
    const tooltip = new SaveTooltip()
    const button = new ButtonHarness()
    await tooltip.read('trigger').should.equal(button.element)
    await button.read('variant').should.equal('outline')
    await button.read('size').should.equal('icon-sm')
    await button.read('label').should.equal('Save Changes')
    await tooltip.read('isOpen').should.be.false()

    await tooltip.hover()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.read('text').should.equal('Save Changes S')
    // the shortcut is a Kbd
    await tooltip.shortcut.read('label').should.equal('S')
    // a screen reader hears it, shortcut and all, with the button
    await tooltip.read('description').should.equal('Save Changes S')
    const contentColor = await tooltip.styleOf('content', 'color')
    // the key takes the tooltip’s text colour
    await tooltip.shortcut.styleOf('element', 'color').should.equal(contentColor)
    await a11yAudit()

    await tooltip.unhover()
    await tooltip.read('isOpen').should.be.false()

    await tooltip.focus()
    // focus shows it too
    await tooltip.read('isOpen').should.be.true()
    await tooltip.pressEscape()
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
