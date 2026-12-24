import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  FieldHarness,
  InputHarness,
  PopoverHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import PopoverForm from 'docs-app/examples/popover-form'

/** The dimensions popover: a page object, with its two fields declared. */
class DimensionsPopover extends PopoverHarness {
  @child(FieldHarness, { index: 0 }) declare widthField: FieldHarness
  @child(FieldHarness, { index: 1 }) declare heightField: FieldHarness
  @child(InputHarness, { index: 0 }) declare width: InputHarness
  @child(InputHarness, { index: 1 }) declare height: InputHarness
}

module('Example | popover-form', function (hooks) {
  setupRenderingTest(hooks)

  test('the button opens a popover with a header and two horizontal fields', async function () {
    await render(<template><PopoverForm /></template>)
    const popover = new DimensionsPopover()
    const button = new ButtonHarness()
    await button.read('label').should.equal('Open Popover')
    await button.read('variant').should.equal('outline')
    await popover.read('isOpen').should.be.false()

    await button.click()
    await popover.read('isOpen').should.be.true()
    // in the top layer
    await popover.read('isShown').should.be.true()
    await popover.read('title').should.equal('Dimensions')
    // its Title names it
    await popover.read('label').should.equal('Dimensions')
    await popover.read('description').should.equal('Set the dimensions for the layer.')
    await popover.read('align').should.equal('start')
    // w-64
    await popover.styleOf('content', 'width').should.equal('256px')

    await popover.widthField.read('orientation').should.equal('horizontal')
    await popover.heightField.read('orientation').should.equal('horizontal')
    // each label names its input
    await popover.width.read('label').should.equal('Width')
    await popover.width.read('value').should.equal('100%')
    await popover.height.read('label').should.equal('Height')
    await popover.height.read('value').should.equal('25px')
    const label = await popover.widthField.boxOf('labelElement')
    const input = await popover.width.boxOf()
    // side by side
    await the(Math.round(label.top + label.height / 2)).should.equal(
      Math.round(input.top + input.height / 2),
    )
    await the(label.right <= input.left).should.be.true()
    await a11yAudit()

    await popover.height.fillIn('40px')
    await popover.height.read('value').should.equal('40px')
    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()
    // focus is back on the button
    await button.read('isFocused').should.be.true()
    await a11yAudit()
  })
})
