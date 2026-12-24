import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Textarea, asTextarea, textareaAttributes, textareaClasses } from '@ember-joinery/ember'
import { TextareaHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const px = (value: string) => Number.parseFloat(value)

module('Integration | components | textarea', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a native textarea with upstream classes and data attributes', async function () {
    await render(<template><Textarea placeholder="Type your message here." /></template>)
    const harness = new TextareaHarness()
    await harness.tagNameOf().should.equal('textarea')
    await harness.classesOf().should.include('jn-textarea')
    await harness.attributeOf('element', 'data-slot').should.equal('textarea')
    await harness.attributeOf('element', 'data-test-jn-name').should.be.null()
    await harness.read('value').should.equal('')
    await harness.read('placeholder').should.equal('Type your message here.')
    await harness.read('label').should.equal('Type your message here.')
    await a11yAudit()
  })

  test('its style sheet sizes it, and it grows with its text', async function () {
    await render(
      <template>
        <Textarea @name="message" aria-label="Message" />
        <Textarea @name="invalid" aria-label="Invalid" aria-invalid="true" />
        <Textarea @name="disabled" aria-label="Disabled" disabled />
      </template>,
    )
    const message = new TextareaHarness('message')
    const style = (property: string) => message.styleOf('element', property)
    // min-h-16
    await style('min-height').should.equal('64px')
    await style('display').should.equal('flex')
    await style('box-sizing').should.equal('border-box')
    await style('border-top-width').should.equal('1px')
    // rounded-lg: the theme's --radius
    await style('border-top-left-radius').should.equal('10px')
    // py-2
    await style('padding-top').should.equal('8px')
    // px-2.5
    await style('padding-left').should.equal('10px')
    // md:text-sm, at this width
    await style('font-size').should.equal('14px')
    // it resizes only up and down, as preflight
    await style('resize').should.equal('vertical')
    await style('outline-style').should.equal('none')

    const empty = px(await style('height'))
    await message.fillIn('One\nTwo\nThree\nFour\nFive\nSix')
    const border = await style('border-top-color')
    // field-sizing-content
    await the(px(await style('height'))).should.be.above(empty)

    const invalid = new TextareaHarness('invalid')
    // aria-invalid: its border
    await invalid.styleOf('element', 'border-top-color').should.not.equal(border)
    // and a ring
    await invalid.styleOf('element', 'box-shadow').should.not.equal('none')
    const disabled = new TextareaHarness('disabled')
    // disabled:opacity-50
    await disabled.styleOf('element', 'opacity').should.equal('0.5')
    await disabled.styleOf('element', 'cursor').should.equal('not-allowed')
    await a11yAudit()
  })

  test('uncontrolled from @defaultValue, or controlled with @value', async function () {
    class State {
      @tracked message = 'Hello'
    }
    const state = new State()
    const heard: string[] = []
    const setMessage = (value: string) => {
      heard.push(value)
      state.message = value.slice(0, 10)
    }
    await render(
      <template>
        <Textarea @name="own" @defaultValue="Draft" aria-label="Draft" />
        <Textarea
          @name="controlled"
          @value={{state.message}}
          @onValueChange={{setMessage}}
          aria-label="Message"
        />
      </template>,
    )
    const own = new TextareaHarness('own')
    await own.read('value').should.equal('Draft')
    await own.fillIn('Second draft')
    // it keeps its own value
    await own.read('value').should.equal('Second draft')

    const controlled = new TextareaHarness('controlled')
    await controlled.read('value').should.equal('Hello')
    await controlled.fillIn('Hello, how are you?')
    await the(heard).should.eql(['Hello, how are you?'])
    // it shows what the caller kept
    await controlled.read('value').should.equal('Hello, how')
    state.message = ''
    await settled()
    // and follows @value
    await controlled.read('value').should.equal('')
    await a11yAudit()
  })

  test('attributes, listeners and the keyboard', async function () {
    let inputs = 0
    const count = () => inputs++
    await render(
      <template>
        <Textarea
          @name="bio"
          name="bio"
          rows="4"
          class="mine"
          required
          aria-label="Bio"
          {{on "input" count}}
        />
        <Textarea @name="off" aria-label="Off" disabled />
        <Textarea @name="last" aria-label="Last" readonly />
      </template>,
    )
    const bio = new TextareaHarness('bio')
    await bio.attributeOf('element', 'name').should.equal('bio')
    await bio.attributeOf('element', 'rows').should.equal('4')
    await bio.classesOf().should.include('mine')
    await bio.read('isRequired').should.be.true()
    await bio.focus()
    await bio.typeIn('Hi')
    await bio.read('value').should.equal('Hi')
    // one input event per key, to the caller’s listener too
    await the(inputs).should.equal(2)

    await tab()
    // Tab skips the disabled one
    await new TextareaHarness('last').read('isFocused').should.be.true()
    await new TextareaHarness('last').read('isReadOnly').should.be.true()
    await new TextareaHarness('off').read('isDisabled').should.be.true()
    await a11yAudit()
  })

  test('the asTextarea modifier makes your own textarea one, the same as the component', async function () {
    await render(
      <template>
        <Textarea @name="x" aria-label="x" data-case="component" />
        <textarea aria-label="x" data-case="modifier" {{asTextarea name="x"}}></textarea>
      </template>,
    )
    const component = FixtureHarness.byCase('component')
    const modifier = FixtureHarness.byCase('modifier')
    await the(rendering(component.element)).should.eql(rendering(modifier.element))
    await component.classesOf().should.eql(textareaClasses().split(' '))
    for (const [name, value] of Object.entries(textareaAttributes({ name: 'x' }))) {
      // each attribute that textareaAttributes() gives
      await component.attributeOf('element', name).should.equal(value ?? null)
    }
    // styled as a textarea
    await TextareaHarness.findAll('x')[1]!.styleOf('element', 'min-height').should.equal('64px')
    await rerender()
    await a11yAudit()
  })

  test('RTL: it reads right to left, from the nearest dir', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Textarea
            @name="rtl"
            aria-label="التعليقات"
            placeholder="تعليقاتك تساعدنا على التحسين..."
          />
        </DirectionProvider>
      </template>,
    )
    const rtl = new TextareaHarness('rtl')
    await rtl.styleOf('element', 'direction').should.equal('rtl')
    await rtl.read('label').should.equal('التعليقات')
    await a11yAudit()
  })

  test('the harness reads its name, description and state through ARIA', async function (assert) {
    await render(
      <template>
        <label for="message-input">Message</label>
        <Textarea @name="message" id="message-input" aria-describedby="message-help" />
        <p id="message-help">Enter your message below.</p>
        <Textarea @name="invalid" aria-label="Invalid" aria-invalid="true" />
      </template>,
    )
    const message = new TextareaHarness('message')
    await message.read('label').should.equal('Message')
    await message.read('description').should.equal('Enter your message below.')
    await message.read('isInvalid').should.be.false()
    await new TextareaHarness('invalid').read('isInvalid').should.be.true()
    await message.focus()
    await message.read('isFocused').should.be.true()
    await message.blur()
    await message.read('isFocused').should.be.false()
    assert.throws(() => new TextareaHarness('missing').element, /no textarea "missing" found/)
    await a11yAudit()
  })
})
