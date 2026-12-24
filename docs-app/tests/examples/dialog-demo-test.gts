import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  DialogHarness,
  FieldGroupHarness,
  InputHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import DialogDemo from 'docs-app/examples/dialog-demo'

/** The profile dialog: a page object, with its fields and buttons declared. */
class EditProfileDialog extends DialogHarness {
  @child(InputHarness, { index: 0 }) declare fullName: InputHarness
  @child(InputHarness, { index: 1 }) declare username: InputHarness

  /** A button of the example's own, by its text. */
  button(text: string): ButtonHarness {
    return this.findAll(ButtonHarness).find(button => button.text === text)!
  }
}

module('Example | dialog-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a profile form in a dialog: Save submits it, Cancel closes it', async function () {
    const submitted: Array<Array<[string, unknown]>> = []
    const record = (event: SubmitEvent) => {
      event.preventDefault()
      submitted.push([...new FormData(event.target as HTMLFormElement).entries()])
    }
    document.addEventListener('submit', record)
    try {
      await render(<template><DialogDemo /></template>)
      const dialog = new EditProfileDialog()
      await dialog.textOf('trigger').should.equal('Open Dialog')
      await dialog.open()
      await dialog.read('label').should.equal('Edit profile')
      await dialog
        .read('descriptionText')
        .should.equal("Make changes to your profile here. Click save when you're done.")
      await the(dialog.find(FieldGroupHarness).fields.map(field => field.label)).should.eql([
        'Name',
        'Username',
      ])
      await dialog.fullName.read('label').should.equal('Name')
      await dialog.fullName.read('value').should.equal('Pedro Duarte')
      await dialog.username.read('value').should.equal('@peduarte')
      await a11yAudit()

      await dialog.username.fillIn('@ada')
      await dialog.button('Save changes').click()
      // the dialog is inside the form, so Save submits its fields
      await the(submitted).should.eql([
        [
          ['name', 'Pedro Duarte'],
          ['username', '@ada'],
        ],
      ])

      await dialog.button('Cancel').click()
      await dialog.read('isOpen').should.be.false()
      await dialog.isFocusedAt('trigger').should.be.true()
      await a11yAudit()
    } finally {
      document.removeEventListener('submit', record)
    }
  })
})
