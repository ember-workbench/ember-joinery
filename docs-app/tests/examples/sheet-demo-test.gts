import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputHarness, SheetHarness, child } from '@ember-joinery/test-support'
import SheetDemo from 'docs-app/examples/sheet-demo'

/** The profile sheet: a page object, with its fields and buttons declared. */
class EditProfileSheet extends SheetHarness {
  @child(InputHarness, { index: 0 }) declare fullName: InputHarness
  @child(InputHarness, { index: 1 }) declare username: InputHarness

  /** A button of the example's own, by its text (the corner's close button left out). */
  button(text: string): ButtonHarness {
    return this.findAll(ButtonHarness).find(
      button => button.text === text && button.element !== this.closeButton,
    )!
  }
}

module('Example | sheet-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a profile form in a sheet from the right', async function () {
    await render(<template><SheetDemo /></template>)
    const sheet = new EditProfileSheet()
    await sheet.textOf('trigger').should.equal('Open')
    await sheet.open()
    await sheet.read('side').should.equal('right')
    await sheet.read('label').should.equal('Edit profile')
    await sheet
      .read('descriptionText')
      .should.equal("Make changes to your profile here. Click save when you're done.")

    // its label names it
    await sheet.fullName.read('label').should.equal('Name')
    await sheet.fullName.read('value').should.equal('Pedro Duarte')
    await sheet.username.read('label').should.equal('Username')
    await sheet.username.read('value').should.equal('@peduarte')
    // focus goes to the first field
    await sheet.fullName.read('isFocused').should.be.true()
    await a11yAudit()

    await sheet.fullName.fillIn('Ada Lovelace')
    await sheet.fullName.read('value').should.equal('Ada Lovelace')
    const save = sheet.button('Save changes')
    await save.attributeOf('element', 'type').should.equal('submit')
    await save.click()
    // Save changes is not a close
    await sheet.read('isOpen').should.be.true()

    const close = sheet.button('Close')
    await close.read('variant').should.equal('outline')
    await close.click()
    // the footer's Close closes it
    await sheet.read('isOpen').should.be.false()
    await sheet.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
