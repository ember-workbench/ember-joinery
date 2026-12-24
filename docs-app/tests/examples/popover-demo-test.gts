import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputHarness, PopoverHarness, child } from '@ember-joinery/test-support'
import PopoverDemo from 'docs-app/examples/popover-demo'

/** The dimensions popover: a page object, with its four fields declared. */
class DimensionsPopover extends PopoverHarness {
  @child(InputHarness, { index: 0 }) declare width: InputHarness
  @child(InputHarness, { index: 1 }) declare maxWidth: InputHarness
  @child(InputHarness, { index: 2 }) declare height: InputHarness
  @child(InputHarness, { index: 3 }) declare maxHeight: InputHarness
}

module('Example | popover-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the button opens a wider popover of labelled fields for the dimensions', async function () {
    await render(<template><PopoverDemo /></template>)
    const popover = new DimensionsPopover()
    const button = new ButtonHarness()
    await button.read('label').should.equal('Open popover')
    await button.read('variant').should.equal('outline')
    await popover.read('isOpen').should.be.false()

    await button.click()
    await popover.read('isOpen').should.be.true()
    // in the top layer
    await popover.read('isShown').should.be.true()
    // with no Title, its trigger names it
    await popover.read('label').should.equal('Open popover')
    // w-80
    await popover.styleOf('content', 'width').should.equal('320px')
    // focus goes to the first field
    await popover.width.read('isFocused').should.be.true()

    // each label names its field
    await popover.width.read('label').should.equal('Width')
    await popover.width.read('value').should.equal('100%')
    await popover.maxWidth.read('label').should.equal('Max. width')
    await popover.maxWidth.read('value').should.equal('300px')
    await popover.height.read('label').should.equal('Height')
    await popover.height.read('value').should.equal('25px')
    await popover.maxHeight.read('label').should.equal('Max. height')
    await popover.maxHeight.read('value').should.equal('none')
    await a11yAudit()

    await popover.height.fillIn('40px')
    await popover.height.read('value').should.equal('40px')
    // typing keeps it open
    await popover.read('isOpen').should.be.true()

    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()
    // focus is back on the button
    await button.read('isFocused').should.be.true()
    await a11yAudit()
  })
})
