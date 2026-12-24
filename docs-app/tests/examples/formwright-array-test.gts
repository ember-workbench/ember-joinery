import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import {
  ButtonHarness,
  CardHarness,
  ToasterHarness,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import { InputFieldHarness, form } from '@ember-joinery/formwright/test-support'
import FormwrightArray from 'docs-app/examples/formwright-array'

class EmailsForm extends FormHarness {
  static override formName = 'contact-emails'

  /** The address at `index`. */
  email(index: number): InputFieldHarness {
    return this.field(`emails.${index}.address`, InputFieldHarness)
  }
}

class ContactEmails extends CardHarness {
  @form(EmailsForm) declare emails: EmailsForm

  get add(): ButtonHarness {
    return this.findAll(ButtonHarness).find(button => button.label === 'Add Email Address')!
  }

  /** The remove button of the address at `index`, while it has one. */
  remove(index: number): ButtonHarness | undefined {
    return this.findAll(ButtonHarness).find(b => b.label === `Remove email ${index + 1}`)
  }
}

module('Example | formwright-array', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('addresses are added, removed and checked one by one, up to five', async function () {
    await render(
      <template>
        <FormwrightArray />
        <Toaster />
      </template>,
    )
    const card = new ContactEmails()
    const { emails } = card
    await card.attributeOf(emails.email(0).control, 'aria-label').should.equal('Email address 1')

    await emails.email(0).fillIn('ada@example.com')
    await emails.email(1).fillIn('not an email')
    await emails.submit()
    await the(emails.email(1).errors).should.eql(['Enter a valid email address.'])
    await the(emails.email(0).errors).should.eql([])
    await a11yAudit()

    await card.remove(1)!.click()
    // the last address has no remove button
    await card.read('remove', 0).should.be.undefined()
    for (let i = 0; i < 4; i++) await card.add.click()
    // five is the most
    await card.add.read('isDisabled').should.be.true()
    for (let i = 4; i > 0; i--) await card.remove(i)!.click()

    await emails.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      emails: [{ address: 'ada@example.com' }],
    })

    await emails.reset()
    // Reset brings back two empty addresses
    await the(emails.email(1).value).should.equal('')
    await a11yAudit()
  })
})
