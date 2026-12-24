import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, FieldHarness, the } from '@ember-joinery/test-support'
import { PhoneInputHarness } from '@ember-joinery/maskito/test-support'
import PhoneInputDemo, { Contact } from 'docs-app/examples/phone-input-demo'

/** The contact form: its three numbers, and the fields around them for their errors. */
class ContactForm {
  phone = new PhoneInputHarness('phone')
  mobile = new PhoneInputHarness('mobile')
  office = new PhoneInputHarness('office')
  save = new ButtonHarness('save')
  get fields(): FieldHarness[] {
    return FieldHarness.findAll()
  }
}

module('Example | phone-input-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('masks as you type, stores E.164, validates', async function () {
    const contact = new Contact()
    await render(<template><PhoneInputDemo @contact={{contact}} /></template>)
    const contactForm = new ContactForm()

    // the stored number, formatted
    await contactForm.phone.read('value').should.equal('+1 212 555-0123')
    await contactForm.phone.read('country').should.equal('US')
    // each picker is named after its number
    await the(
      [contactForm.phone, contactForm.mobile, contactForm.office].map(field => field.picker.label),
    ).should.eql(['Phone country', 'UK mobile country', 'Office country'])

    // its default country
    await contactForm.mobile.read('country').should.equal('GB')
    await contactForm.mobile.typeText('7400123456')
    await contactForm.mobile.read('value').should.equal('+44 7400 123456')
    await the(contact.mobile).should.equal('+447400123456')

    await contactForm.office.paste('+33612')
    // a pasted number picks its country
    await contactForm.office.read('country').should.equal('FR')
    await contactForm.phone.fillIn('+447400123456')
    // and so does one autofilled
    await contactForm.phone.read('country').should.equal('GB')
    await the(contact.phone).should.equal('+447400123456')
    await contactForm.save.click()
    await the(contactForm.fields.map(field => field.error)).should.eql([
      '',
      '',
      'That number looks off',
    ])
    await contactForm.office.read('isInvalid').should.be.true()

    await contactForm.office.paste('+33 6 12 34 56 78')
    await the(contact.office).should.equal('+33612345678')
    // checked again as it changes
    await the(contactForm.fields.map(field => field.error)).should.eql(['', '', ''])
    await a11yAudit()
  })
})
