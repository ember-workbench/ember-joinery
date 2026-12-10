import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { FieldHarness, pressKey, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  PhoneInput,
  callingCode,
  countryFlag,
  countryOfPhone,
  formatPhone,
  isValidPhone,
  phoneCountries,
  type CountryCode,
} from '@ember-joinery/maskito'
import { Phone } from 'test-app/tests/helpers/harnesses/components/phone-input'

class State {
  @tracked value: string | null | undefined = undefined
  @tracked country: CountryCode | undefined = undefined
  changes: Array<string | null> = []
  countries: string[] = []
  take = true
  onValueChange = (value: string | null) => {
    this.changes.push(value)
    if (this.take) this.value = value
  }
  onCountryChange = (country: CountryCode) => {
    this.countries.push(country)
    if (this.take) this.country = country
  }
}

const EUROPE: CountryCode[] = ['GB', 'FR', 'DE']

module('Integration | components | phone-input', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders an Input Group: a tel input, and a country picker in its addon', async function () {
    await render(
      <template>
        <PhoneInput @name="phone" aria-label="Phone" placeholder="+1 212 555-0123" />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.classesOf('group').should.include('jn-input-group')
    await phone.attributeOf('group', 'role').should.equal('group')
    await phone.attributeOf('group', 'data-slot').should.equal('input-group')
    await phone.classesOf('control').should.include('jn-input')
    await phone.classesOf('control').should.include('jn-input-group-input')
    // the group's focus and invalid rings follow it
    await phone.attributeOf('control', 'data-slot').should.equal('input-group-control')
    await phone.attributeOf('control', 'type').should.equal('tel')
    // browsers can fill in the number
    await phone.attributeOf('control', 'autocomplete').should.equal('tel')
    // phones show a dial pad
    await phone.attributeOf('control', 'inputmode').should.equal('tel')
    // a number reads left to right
    await phone.attributeOf('control', 'dir').should.equal('ltr')
    await phone.classesOf('addon').should.include('jn-input-group-addon-align-inline-start')
    await phone.attributeOf('addon', 'data-align').should.equal('inline-start')
    const picker = phone.picker
    // the picker is a ghost Input Group Button
    await picker.classesOf('trigger').should.include('jn-input-group-button')
    await picker.attributeOf('trigger', 'data-variant').should.equal('ghost')
    await picker.attributeOf('trigger', 'role').should.equal('combobox')
    await picker.attributeOf('trigger', 'aria-expanded').should.equal('false')
    // named after the input
    await picker.read('label').should.equal('Phone country')
    // the United States, with no value or country
    await phone.read('country').should.equal('US')
    // named for assistive technology
    await phone.read('countryName').should.equal('United States')
    await phone.read('flag').should.equal(countryFlag('US'))
    await phone.read('label').should.equal('Phone')
    await phone.read('value').should.equal('')

    // Input Group's h-8
    await phone.styleOf('group', 'height').should.equal('32px')
    await phone.styleOf('group', 'border-top-width').should.equal('1px')
    // the button's h-6
    await picker.styleOf('trigger', 'height').should.equal('24px')
    // the input's border is the group's
    await phone.styleOf('control', 'border-top-width').should.equal('0px')
    // the picker sits before the input
    await the((await phone.boxOf('addon')).right).should.not.be.above(
      (await phone.boxOf('control')).left + 1,
    )
    await a11yAudit()
  })

  test('typing stores the number in E.164 form, and shows it masked', async function () {
    const state = new State()
    await render(
      <template>
        <PhoneInput @name="phone" @onValueChange={{state.onValueChange}} aria-label="Phone" />
      </template>,
    )
    const phone = new Phone('phone')

    await phone.typeText('212')
    // the country's calling code goes in front
    await phone.read('value').should.equal('+1 212')
    // while it is typed, the digits so far
    await the(state.changes.at(-1)).should.equal('+1212')
    await phone.typeText('5550123')
    await phone.read('value').should.equal('+1 212 555-0123')
    await the(state.changes.at(-1)).should.equal('+12125550123')
    await phone.typeText('9')
    // nothing goes past a whole number
    await phone.read('value').should.equal('+1 212 555-0123')

    await phone.backspace(12)
    // Backspace leaves the calling code
    await phone.read('value').should.equal('+1 ')
    // which is no number: null
    await the(state.changes.at(-1)).should.be.null()
    await a11yAudit()
  })

  test('the calling code goes in on focus, and comes out on blur if nothing follows it', async function () {
    await render(<template><PhoneInput @name="phone" aria-label="Phone" /></template>)
    const phone = new Phone('phone')
    await phone.focus()
    // in front, ready for the first digit
    await phone.read('value').should.equal('+1 ')
    await phone.blur()
    // out again, so the placeholder shows
    await phone.read('value').should.equal('')

    await phone.typeText('212')
    await phone.blur()
    // it stays in front of a number
    await phone.read('value').should.equal('+1 212')
    await a11yAudit()
  })

  test('controlled, it shows @value formatted, follows it, and undoes a change it is not given back', async function () {
    const state = new State()
    state.value = '+12125550123'
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @value={{state.value}}
          @onValueChange={{state.onValueChange}}
          aria-label="Phone"
        />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.read('value').should.equal('+1 212 555-0123')

    state.value = '+447400123456'
    await rerender()
    // a number from elsewhere shows in its own format
    await phone.read('value').should.equal('+44 7400 123456')
    // and switches the country to its own
    await phone.read('country').should.equal('GB')

    state.take = false
    await phone.backspace()
    // a change not taken is undone
    await phone.read('value').should.equal('+44 7400 123456')
    await the(state.changes.at(-1)).should.equal('+44740012345')

    state.take = true
    state.value = null
    await rerender()
    // null empties it
    await phone.read('value').should.equal('')
    await a11yAudit()
  })

  test('uncontrolled, it starts from @defaultValue, in that number’s country', async function () {
    await render(
      <template>
        <PhoneInput @name="phone" @defaultValue="+33612345678" aria-label="Phone" />
        <PhoneInput @name="canada" @defaultValue="+14165550123" aria-label="Canada" />
        <PhoneInput @name="japan" @defaultCountry="JP" aria-label="Japan" />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.read('value').should.equal('+33 6 12-34-56-78')
    await phone.read('country').should.equal('FR')
    await phone.read('countryName').should.equal('France')
    // a +1 number of Canada is Canadian
    await new Phone('canada').read('country').should.equal('CA')
    const japan = new Phone('japan')
    // @defaultCountry, with no value
    await japan.read('country').should.equal('JP')
    await japan.typeText('9012345678')
    await japan.read('value').should.equal('+81 90 1234-5678')
    await a11yAudit()
  })

  test('choosing a country moves the national number to its calling code, and focus to the input', async function () {
    const state = new State()
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @onValueChange={{state.onValueChange}}
          @onCountryChange={{state.onCountryChange}}
          aria-label="Phone"
        />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.typeText('7400123456')
    // typed as a number of the United States
    await phone.read('value').should.equal('+1 740 012-3456')

    await phone.selectCountry('GB')
    await phone.read('country').should.equal('GB')
    // @onCountryChange hears it
    await the(state.countries).should.eql(['GB'])
    // the digits typed stay, under +44
    await phone.read('value').should.equal('+44 7400 123456')
    await the(state.changes.at(-1)).should.equal('+447400123456')
    // focus goes to the input, to go on typing
    await phone.read('isFocused').should.be.true()
    await phone.picker.read('isOpen').should.be.false()

    await phone.picker.open()
    await phone.picker.pressEscape()
    // Escape sends focus back to the picker, as a Select does
    await phone.picker.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('the picker lists every country by name, with its flag and calling code', async function () {
    await render(<template><PhoneInput @name="phone" aria-label="Phone" /></template>)
    const phone = new Phone('phone')
    const countries = await phone.countries()
    // every country the metadata has
    await the(countries).should.have.length(phoneCountries().length)
    // in order of their names: Afghanistan first
    await the(countries[0]).should.equal('AF')
    // below the picker, as a dropdown
    await phone.picker.read('position').should.equal('popper')
    await phone.picker
      .textOf(phone.picker.option('GB'))
      .should.equal(`${countryFlag('GB')} United Kingdom +44`)
    await phone.attributeOf(phone.optionFlag('GB'), 'aria-hidden').should.equal('true')
    // the country shown is selected
    await phone.picker.read('isOptionSelected', 'US').should.be.true()
    const content = phone.picker.content!
    // no taller than 18rem
    await the((await phone.picker.boxOf('content')).height).should.not.be.above(288 + 1)
    // As if the page left 120px for it; its transition (`duration-100`) would ease the change.
    content.style.setProperty('transition', 'none')
    content.style.setProperty('--radix-select-content-available-height', '120px')
    // nor than the space left on the page, as a Select
    await phone.picker.styleOf('content', 'max-height').should.equal('120px')
    await a11yAudit()
  })

  test('@countries narrows the list and keeps its order; @locale names them', async function () {
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @countries={{EUROPE}}
          @defaultCountry="FR"
          @locale="fr"
          aria-label="Téléphone"
        />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.read('countryName').should.equal('France')
    await phone.read('countries').should.eql(['GB', 'FR', 'DE'])
    await the(phone.picker.optionTexts.map(text => text.replace(/^\S+ /, ''))).should.eql([
      'Royaume-Uni +44',
      'France +33',
      'Allemagne +49',
    ])
    await a11yAudit()
  })

  test('pasting an international number switches to its country', async function () {
    const state = new State()
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @onValueChange={{state.onValueChange}}
          @onCountryChange={{state.onCountryChange}}
          aria-label="Phone"
        />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.paste('+33 6 12 34 56 78')
    await phone.read('country').should.equal('FR')
    await phone.read('value').should.equal('+33 6 12-34-56-78')
    await the(state.changes.at(-1)).should.equal('+33612345678')
    await the(state.countries).should.eql(['FR'])

    await phone.paste('0049 1512 3456789')
    // 00 reads as +
    await phone.read('country').should.equal('DE')
    await the(state.changes.at(-1)).should.equal('+4915123456789')

    await phone.paste('030 1234')
    // a national number stays in the country
    await phone.read('country').should.equal('DE')
    await a11yAudit()
  })

  test('an international number filled in at once (autofill) or dropped switches to its country', async function () {
    const state = new State()
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @onValueChange={{state.onValueChange}}
          @onCountryChange={{state.onCountryChange}}
          aria-label="Phone"
        />
        <PhoneInput @name="national" @national={{true}} aria-label="National" />
      </template>,
    )
    const phone = new Phone('phone')
    // `phone.fillIn()` sends what Chrome's autofill does: the whole number, and an input with no type.
    await phone.fillIn('+447400123456')
    // not read as a number of the United States
    await phone.read('country').should.equal('GB')
    await phone.read('value').should.equal('+44 7400 123456')
    // the number filled in, stored
    await the(state.changes.at(-1)).should.equal('+447400123456')
    await the(state.countries).should.eql(['GB'])

    await phone.fillIn('+33 6 12 34 56 78')
    // written with spaces
    await phone.read('country').should.equal('FR')
    await the(state.changes.at(-1)).should.equal('+33612345678')

    await phone.fillIn('0049 1512 3456789')
    // 00 reads as +
    await phone.read('country').should.equal('DE')
    await the(state.changes.at(-1)).should.equal('+4915123456789')

    await phone.fillIn('+1 212 555 0123')
    await phone.read('country').should.equal('US')
    await phone.read('value').should.equal('+1 212 555-0123')

    await phone.fillIn('2125550199')
    // a national number is the mask’s
    await phone.read('value').should.equal('+1 212 555-0199')
    await the(state.changes.at(-1)).should.equal('+12125550199')

    await phone.clear()
    await phone.drop('+44 7400 123456')
    // a number dropped in switches too
    await phone.read('country').should.equal('GB')
    await phone.read('value').should.equal('+44 7400 123456')
    await the(state.changes.at(-1)).should.equal('+447400123456')

    const national = new Phone('national')
    await national.fillIn('+447400123456')
    // in the national format too
    await national.read('country').should.equal('GB')
    await national.read('value').should.equal('07400 123456')
    await national.fillIn('+12125550123')
    // its calling code beside the flag
    await national.read('value').should.equal('(212) 555-0123')
    await national.read('callingCode').should.equal('+1')
    await a11yAudit()
  })

  test('a number from a country the list leaves out is turned away', async function () {
    const state = new State()
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @countries={{EUROPE}}
          @defaultCountry="GB"
          @onValueChange={{state.onValueChange}}
          aria-label="Phone"
        />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.paste('+1 212 555 0123')
    // the country stays
    await phone.read('country').should.equal('GB')
    // and nothing goes in after its calling code
    await phone.read('value').should.equal('+44 ')
    // so no other number is stored
    await the(state.changes).should.eql([])

    await phone.typeText('7400123456')
    await phone.fillIn('+12125550123')
    // filled in, it is undone
    await phone.read('value').should.equal('+44 7400 123456')
    await the(state.changes.at(-1)).should.equal('+447400123456')
    await phone.drop('+1 212 555 0123')
    // dropped, it never goes in
    await phone.read('value').should.equal('+44 7400 123456')

    await phone.paste('+33 6 12 34 56 78')
    // a country the list has is switched to
    await phone.read('country').should.equal('FR')
    await phone.paste('+999 123')
    // as is a calling code no country has
    await phone.read('value').should.equal('+33 6 12-34-56-78')
    await a11yAudit()
  })

  test('with @countries and no country or value, it starts on the first of them', async function () {
    await render(
      <template><PhoneInput @name="phone" @countries={{EUROPE}} aria-label="Phone" /></template>,
    )
    const phone = new Phone('phone')
    // not the United States, which the list leaves out
    await phone.read('country').should.equal('GB')
    await phone.read('countryName').should.equal('United Kingdom')
    await phone.typeText('7400123456')
    // with its mask
    await phone.read('value').should.equal('+44 7400 123456')
    await a11yAudit()
  })

  test('@national shows the national format, with the calling code by the flag', async function () {
    const state = new State()
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @national={{true}}
          @defaultValue="+12125550123"
          @onValueChange={{state.onValueChange}}
          aria-label="Phone"
        />
        <PhoneInput @name="uk" @national={{true}} @defaultCountry="GB" aria-label="UK" />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.read('value').should.equal('(212) 555-0123')
    await phone.read('callingCode').should.equal('+1')
    await phone.backspace(4)
    // the value is still E.164
    await the(state.changes.at(-1)).should.equal('+1212555')

    await phone.selectCountry('CA')
    // Canada shares +1
    await phone.read('country').should.equal('CA')
    // so the number stays as it is
    await phone.read('value').should.equal('(212) 555')
    await phone.read('callingCode').should.equal('+1')

    const uk = new Phone('uk')
    await uk.typeText('07400123456')
    // with the national prefix
    await uk.read('value').should.equal('07400 123456')
    await uk.read('callingCode').should.equal('+44')
    await a11yAudit()
  })

  test('controlled country: @country and @onCountryChange', async function () {
    const state = new State()
    state.country = 'GB'
    await render(
      <template>
        <PhoneInput
          @name="phone"
          @country={{state.country}}
          @onCountryChange={{state.onCountryChange}}
          @value={{state.value}}
          @onValueChange={{state.onValueChange}}
          aria-label="Phone"
        />
      </template>,
    )
    const phone = new Phone('phone')
    await phone.read('country').should.equal('GB')
    state.country = 'DE'
    await rerender()
    // it follows @country
    await phone.read('country').should.equal('DE')
    await phone.typeText('15123456789')
    await the(state.value).should.equal('+4915123456789')

    state.take = false
    await phone.selectCountry('FR')
    // it asks for the change
    await the(state.countries).should.eql(['FR'])
    // and keeps the country it is given
    await phone.read('country').should.equal('DE')
    // and the number
    await the(state.value).should.equal('+4915123456789')
    await a11yAudit()
  })

  test('the picker takes the keyboard as a Select: arrows open it, typing chooses', async function () {
    await render(
      <template><PhoneInput @name="phone" @countries={{EUROPE}} aria-label="Phone" /></template>,
    )
    const phone = new Phone('phone')
    // the first of @countries
    await phone.read('country').should.equal('GB')
    await phone.focus()
    await tab()
    // Tab moves from the input to the picker
    await phone.picker.isFocusedAt('trigger').should.be.true()
    await phone.picker.typeahead('fr')
    // typing a name on the closed picker chooses it
    await phone.read('country').should.equal('FR')
    await phone.picker.openWithKeyboard('ArrowDown')
    await phone.picker.read('isOpen').should.be.true()
    // on the country chosen
    await phone.picker.read('highlighted').should.equal('FR')
    await pressKey('ArrowDown')
    await pressKey('Enter')
    await phone.read('country').should.equal('DE')
    // and focus is in the input
    await phone.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('@disabled disables the input and the picker', async function () {
    await render(
      <template><PhoneInput @name="phone" @disabled={{true}} aria-label="Phone" /></template>,
    )
    const phone = new Phone('phone')
    await phone.read('isDisabled').should.be.true()
    await the(phone.control.disabled).should.be.true()
    // the group's has-disabled:opacity-50
    await phone.styleOf('group', 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('in a Field, its label and description name and describe the input', async function () {
    await render(
      <template>
        <Field>
          <FieldLabel for="field-phone">Mobile</FieldLabel>
          <PhoneInput
            id="field-phone"
            @name="phone"
            aria-describedby="field-phone-hint"
            aria-invalid="true"
          />
          <FieldDescription id="field-phone-hint">We text a code to it.</FieldDescription>
        </Field>
      </template>,
    )
    const field = new FieldHarness()
    const phone = field.find(Phone)
    await phone.read('label').should.equal('Mobile')
    await phone.read('description').should.equal('We text a code to it.')
    await phone.read('isInvalid').should.be.true()
    // the group rings an invalid input
    await phone
      .styleOf('group', 'border-top-color')
      .should.not.equal(await field.styleOf('element', 'color'))
    await a11yAudit()
  })

  test('each picker is named after its input, so several of them differ', async function () {
    await render(
      <template>
        <Field>
          <FieldLabel for="names-home">Home</FieldLabel>
          <PhoneInput id="names-home" @name="home" />
        </Field>
        <Field>
          <FieldLabel id="names-work-label" for="names-work">Work</FieldLabel>
          <PhoneInput id="names-work" @name="work" />
        </Field>
        <span id="names-mobile-label">Mobile</span>
        <PhoneInput @name="mobile" aria-labelledby="names-mobile-label" />
        <PhoneInput @name="fax" aria-label="Fax" />
        <PhoneInput @name="own" aria-label="Phone" @countryLabel="Country of the phone" />
      </template>,
    )
    const home = new Phone('home')
    // its <label>'s text, then country
    await home.picker.read('label').should.equal('Home country')
    await new Phone('work').picker.read('label').should.equal('Work country')
    // a label with an id is named by it, so a new label text follows
    await new Phone('work').picker
      .attributeOf('trigger', 'aria-labelledby')
      .should.match(/^names-work-label /)
    // its aria-labelledby
    await new Phone('mobile').picker.read('label').should.equal('Mobile country')
    // its aria-label
    await new Phone('fax').picker.read('label').should.equal('Fax country')
    // @countryLabel names it instead
    await new Phone('own').picker.read('label').should.equal('Country of the phone')
    await a11yAudit()
  })

  test('@formName puts the number in a form, in E.164 form', async function () {
    await render(
      <template>
        <form data-test-form>
          <PhoneInput @name="phone" @formName="phone" @defaultCountry="GB" aria-label="Phone" />
        </form>
      </template>,
    )
    const phone = new Phone('phone')
    const contact = new FixtureHarness('form').element as HTMLFormElement
    // empty while it holds no number
    await the(new FormData(contact).get('phone')).should.equal('')
    await phone.typeText('7400123456')
    await settled()
    await the(new FormData(contact).get('phone')).should.equal('+447400123456')
    await a11yAudit()
  })

  test('right to left, the picker moves to the right and the number still reads left to right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <PhoneInput
            @name="phone"
            @defaultValue="+966501234567"
            @locale="ar"
            aria-label="الهاتف"
          />
        </DirectionProvider>
      </template>,
    )
    const phone = new Phone('phone')
    // the picker is at the inline start: the right
    await the((await phone.boxOf('addon')).left).should.not.be.below(
      (await phone.boxOf('control')).right - 1,
    )
    await phone.styleOf('control', 'direction').should.equal('ltr')
    // at the start of the field
    await phone.styleOf('control', 'text-align').should.equal('right')
    await phone.read('value').should.equal('+966 50 123-4567')
    // named in Arabic
    await phone.read('countryName').should.equal('المملكة العربية السعودية')
    await a11yAudit()
  })

  test('its helpers read, check and show numbers', async function () {
    await the(isValidPhone('+12125550123')).should.be.true()
    await the(isValidPhone('+1212')).should.be.false()
    await the(isValidPhone(null)).should.be.false()
    // a national number, read as the country’s
    await the(isValidPhone('2125550123', 'US')).should.be.true()
    await the(formatPhone('+447400123456')).should.equal('+44 7400 123456')
    await the(formatPhone('not a number')).should.equal('not a number')
    await the(formatPhone(null)).should.equal('')
    await the(countryOfPhone('+33612345678')).should.equal('FR')
    // the country given, while its code fits
    await the(countryOfPhone('+1', 'CA')).should.equal('CA')
    // the main country of a calling code
    await the(countryOfPhone('+44')).should.equal('GB')
    await the(countryOfPhone('212')).should.be.undefined()
    await the(callingCode('JP')).should.equal('81')
    await the(countryFlag('fr')).should.equal('🇫🇷')
    await render(<template><PhoneInput @name="phone" aria-label="Phone" /></template>)
    await a11yAudit()
  })
})
