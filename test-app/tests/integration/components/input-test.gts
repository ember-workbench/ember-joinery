import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Input, asInput, inputAttributes, inputClasses } from '@ember-joinery/ember'
import { InputHarness, tab, the } from '@ember-joinery/test-support'

class State {
  @tracked value = ''
}

module('Integration | components | input', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a native input with upstream classes and data attributes', async function () {
    await render(<template><Input placeholder="Enter text" /></template>)
    const harness = new InputHarness()
    await harness.tagNameOf().should.equal('input')
    await harness.classesOf().should.include('jn-input')
    await harness.attributeOf('element', 'data-slot').should.equal('input')
    await harness.attributeOf('element', 'placeholder').should.equal('Enter text')
    // it leaves type to the caller, as upstream
    await harness.attributeOf('element', 'type').should.be.null()
    await harness.attributeOf('element', 'data-test-jn-name').should.be.null()
    // so it is a text input
    await harness.read('type').should.equal('text')
    await harness.read('value').should.equal('')
    await harness.read('placeholder').should.equal('Enter text')
    // with nothing else, the placeholder names it
    await harness.read('label').should.equal('Enter text')
    await a11yAudit()
  })

  test('its style sheet sizes and colours it, without Tailwind', async function () {
    await render(
      <template>
        <Input @name="plain" aria-label="Plain" placeholder="Plain" />
        <Input @name="invalid" aria-label="Invalid" aria-invalid="true" />
        <Input @name="disabled" aria-label="Disabled" disabled />
      </template>,
    )
    const plain = new InputHarness('plain')
    const style = (property: string) => plain.styleOf('element', property)
    // h-8, border included
    await style('height').should.equal('32px')
    await style('box-sizing').should.equal('border-box')
    await style('border-top-width').should.equal('1px')
    // rounded-lg: the theme's --radius
    await style('border-top-left-radius').should.equal('10px')
    // px-2.5
    await style('padding-left').should.equal('10px')
    // py-1
    await style('padding-top').should.equal('4px')
    // md:text-sm, at this width
    await style('font-size').should.equal('14px')
    // it takes the page's font, as preflight gives upstream's
    await style('font-family').should.equal(getComputedStyle(document.body).fontFamily)
    // bg-transparent
    await style('background-color').should.equal('rgba(0, 0, 0, 0)')
    // w-full: as wide as its container
    await style('width').should.equal(getComputedStyle(plain.element.parentElement!).width)
    // a placeholder at full opacity, as preflight
    await plain.styleOf('element', 'opacity', '::placeholder').should.equal('1')
    // in the muted colour
    await plain.styleOf('element', 'color', '::placeholder').should.not.equal(await style('color'))

    const invalid = new InputHarness('invalid')
    // aria-invalid: its border
    await invalid
      .styleOf('element', 'border-top-color')
      .should.not.equal(await style('border-top-color'))
    // and a ring
    await invalid.styleOf('element', 'box-shadow').should.not.equal('none')

    const disabled = new InputHarness('disabled')
    // disabled:opacity-50
    await disabled.styleOf('element', 'opacity').should.equal('0.5')
    await disabled.styleOf('element', 'cursor').should.equal('not-allowed')
    await disabled.styleOf('element', 'pointer-events').should.equal('none')
    await a11yAudit()
  })

  test('focus shows the ring, and dark mode tints it', async function () {
    await render(
      <template>
        <Input @name="light" aria-label="Light" />
        <div class="dark"><Input @name="dark" aria-label="Dark" /></div>
      </template>,
    )
    const light = new InputHarness('light')
    const before = await light.styleOf('element', 'border-top-color')
    await light.focus()
    // focus-visible:border-ring
    await light.styleOf('element', 'border-top-color').should.not.equal(before)
    // focus-visible:ring-3
    await light.styleOf('element', 'box-shadow').should.not.equal('none')
    // outline-none: the ring replaces it
    await light.styleOf('element', 'outline-style').should.equal('none')

    // dark:bg-input/30
    await new InputHarness('dark')
      .styleOf('element', 'background-color')
      .should.not.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })

  test('a file input styles its button, and the harness chooses files', async function () {
    await render(<template><Input @name="picture" type="file" aria-label="Picture" /></template>)
    const picture = new InputHarness('picture')
    await picture.read('type').should.equal('file')
    const button = (property: string) =>
      picture.styleOf('element', property, '::file-selector-button')
    // file:h-6
    await button('height').should.equal('24px')
    // file:text-sm
    await button('font-size').should.equal('14px')
    // file:font-medium
    await button('font-weight').should.equal('500')
    // file:border-0
    await button('border-top-width').should.equal('0px')
    // file:bg-transparent
    await button('background-color').should.equal('rgba(0, 0, 0, 0)')
    // file:inline-flex
    await button('display').should.equal('inline-flex')

    await picture.chooseFiles([new File(['x'], 'photo.png', { type: 'image/png' })])
    await picture.read('fileNames').should.eql(['photo.png'])
    await a11yAudit()
  })

  test('uncontrolled, it keeps its own value, from @defaultValue', async function () {
    const heard: string[] = []
    const record = (value: string) => void heard.push(value)
    await render(
      <template>
        <Input @name="name" @defaultValue="Ada" @onValueChange={{record}} aria-label="Name" />
      </template>,
    )
    const name = new InputHarness('name')
    await name.read('value').should.equal('Ada')
    await name.fillIn('Grace')
    await name.read('value').should.equal('Grace')
    await name.clear()
    await name.read('value').should.equal('')
    // @onValueChange hears each change
    await the(heard).should.eql(['Grace', ''])
    await a11yAudit()
  })

  test('controlled, it shows @value, and @onValueChange decides', async function () {
    const state = new State()
    state.value = 'ada'
    const heard: string[] = []
    const setUsername = (value: string) => {
      heard.push(value)
      state.value = value.toLowerCase().replace(/\s+/g, '')
    }
    const refuse = (value: string) => void heard.push(value)
    await render(
      <template>
        <Input
          @name="username"
          @value={{state.value}}
          @onValueChange={{setUsername}}
          aria-label="Username"
        />
        <Input @name="locked" @value="locked" @onValueChange={{refuse}} aria-label="Locked" />
      </template>,
    )
    const username = new InputHarness('username')
    await username.fillIn('Grace Hopper')
    await the(state.value).should.equal('gracehopper')
    // it shows what the caller made of it
    await username.read('value').should.equal('gracehopper')

    state.value = 'lin'
    await settled()
    // and follows @value
    await username.read('value').should.equal('lin')

    const locked = new InputHarness('locked')
    await locked.fillIn('changed')
    // a change the caller refuses is undone
    await locked.read('value').should.equal('locked')
    await the(heard).should.eql(['Grace Hopper', 'changed'])
    await a11yAudit()
  })

  test('it takes attributes and listeners on the input', async function () {
    let inputs = 0
    const count = () => inputs++
    await render(
      <template>
        <Input
          @name="email"
          type="email"
          name="email"
          class="mine"
          required
          readonly
          placeholder="name@example.com"
          aria-label="Email"
          {{on "input" count}}
        />
        <Input @name="search" type="search" aria-label="Search" {{on "input" count}} />
      </template>,
    )
    const email = new InputHarness('email')
    await email.attributeOf('element', 'type').should.equal('email')
    await email.attributeOf('element', 'name').should.equal('email')
    await email.classesOf().should.include('mine')
    await email.classesOf().should.include('jn-input')
    await email.read('type').should.equal('email')
    await email.read('isRequired').should.be.true()
    await email.read('isReadOnly').should.be.true()

    await new InputHarness('search').fillIn('shadcn')
    // the caller’s listener runs too
    await the(inputs).should.equal(1)
    await a11yAudit()
  })

  test('keyboard: it is in the tab order, and typing fills it in', async function () {
    await render(
      <template>
        <Input @name="first" aria-label="First" />
        <Input @name="off" aria-label="Off" disabled />
        <Input @name="last" aria-label="Last" />
      </template>,
    )
    const first = new InputHarness('first')
    const last = new InputHarness('last')
    await first.focus()
    await first.read('isFocused').should.be.true()
    await first.typeIn('Ada')
    // each key types a character
    await first.read('value').should.equal('Ada')

    await tab()
    // Tab skips the disabled input
    await last.read('isFocused').should.be.true()
    await new InputHarness('off').read('isDisabled').should.be.true()
    await last.blur()
    await last.read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('the asInput modifier makes your own input one, the same as the component', async function () {
    await render(
      <template>
        <Input @name="x" aria-label="x" data-case="component" />
        <input aria-label="x" data-case="modifier" {{asInput name="x"}} />
        <Input aria-label="y" data-case="component" />
        <input aria-label="y" data-case="modifier" {{asInput}} />
      </template>,
    )
    const inputs = InputHarness.findAll()
    const components = inputs.filter(input => input.element.dataset['case'] === 'component')
    const modifiers = inputs.filter(input => input.element.dataset['case'] === 'modifier')
    await the(components).should.have.length(2)
    for (const [index, component] of components.entries()) {
      // each pair renders the same
      await the(rendering(component.element)).should.eql(rendering(modifiers[index]!.element))
    }
    await components[0]!.classesOf().should.eql(inputClasses().split(' '))
    for (const [name, value] of Object.entries(inputAttributes({ name: 'x' }))) {
      // each attribute that inputAttributes gives
      await components[0]!.attributeOf('element', name).should.equal(value ?? null)
    }

    const mine = InputHarness.findAll('x')[1]!
    // styled as an input
    await mine.styleOf('element', 'height').should.equal('32px')
    await mine.fillIn('typed')
    // the harness drives it
    await mine.read('value').should.equal('typed')
    await rerender()
    await a11yAudit()
  })

  test('RTL: it reads right to left, from the nearest dir', async function () {
    await render(
      <template>
        <Input @name="ltr" aria-label="API key" placeholder="sk-..." />
        <DirectionProvider @dir="rtl">
          <Input @name="rtl" aria-label="مفتاح API" placeholder="sk-..." />
        </DirectionProvider>
      </template>,
    )
    const ltr = new InputHarness('ltr')
    const rtl = new InputHarness('rtl')
    await ltr.styleOf('element', 'direction').should.equal('ltr')
    // its text starts on the right
    await rtl.styleOf('element', 'direction').should.equal('rtl')
    // with the same padding at its start
    await rtl
      .styleOf('element', 'padding-right')
      .should.equal(await ltr.styleOf('element', 'padding-left'))
    await a11yAudit()
  })

  test('the harness reads its name, description and state through ARIA', async function (assert) {
    await render(
      <template>
        <label for="email-input">Email</label>
        <Input @name="for" id="email-input" aria-describedby="email-help email-error" />
        <p id="email-help">We'll never share it.</p>
        <p id="email-error">Enter a valid email.</p>
        <label>Wrapped <Input @name="wrapped" /></label>
        <span id="caption">From a caption</span>
        <Input @name="labelled" aria-labelledby="caption" aria-label="Ignored" />
        <Input @name="invalid" aria-label="Invalid" aria-invalid="true" />
        {{! eslint-disable-next-line ember/template-no-invalid-aria-attributes -- The test is about an empty value. }}
        <Input @name="empty" aria-label="Empty" aria-invalid="" />
        <Input @name="valid" aria-label="Valid" aria-invalid="false" />
      </template>,
    )
    const email = new InputHarness('for')
    // its <label for>
    await email.read('label').should.equal('Email')
    await email.read('description').should.equal("We'll never share it. Enter a valid email.")
    // a label around it
    await new InputHarness('wrapped').read('label').should.equal('Wrapped')
    // aria-labelledby first
    await new InputHarness('labelled').read('label').should.equal('From a caption')
    // none without one
    await new InputHarness('wrapped').read('description').should.equal('')
    await new InputHarness('invalid').read('isInvalid').should.be.true()
    // an empty aria-invalid is false
    await new InputHarness('empty').read('isInvalid').should.be.false()
    await new InputHarness('valid').read('isInvalid').should.be.false()
    assert.throws(() => new InputHarness('missing').element, /no input "missing" found/)
    await a11yAudit()
  })
})
