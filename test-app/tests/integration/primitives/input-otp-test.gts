import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  InputOTP,
  INPUT_OTP_LABEL,
  REGEXP_ONLY_CHARS,
  REGEXP_ONLY_DIGITS,
  REGEXP_ONLY_DIGITS_AND_CHARS,
} from '@ember-joinery/primitives/input-otp'
import { InputOTPHarness, fillOTP, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | input-otp', function (hooks) {
  setupRenderingTest(hooks)

  test('one invisible native input over the slots it yields', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{6}} @name="code" @containerClass="mine" as |otp|>
          {{#each otp.slots as |slot|}}
            <otp.Slot @index={{slot.index}} class="slot" />
          {{/each}}
        </InputOTP>
      </template>,
    )
    const otp = new InputOTPHarness('code')
    await otp.tagNameOf('element').should.equal('div')
    await otp.classesOf('element').should.include('mine')
    await otp.attributeOf('element', 'data-input-otp-container').should.not.be.null()
    await otp.attributeOf('input', 'autocomplete').should.equal('one-time-code')
    await otp.attributeOf('input', 'inputmode').should.equal('numeric')
    await otp.attributeOf('input', 'maxlength').should.equal('6')
    await otp.attributeOf('input', 'data-input-otp').should.not.be.null()
    await otp.attributeOf('input', 'data-input-otp-placeholder-shown').should.equal('true')
    await otp.attributeOf('input', 'pattern').should.be.null()
    await otp.read('slots').should.have.length(6)
    await otp.read('chars').should.eql(['', '', '', '', '', ''])
    await otp.classesOf(otp.slot(0)).should.include('slot')
    await otp.attributeOf(otp.slot(0), 'data-active').should.equal('false')
    // it names itself when nothing else does
    await otp.read('label').should.equal(INPUT_OTP_LABEL)
    await otp.read('maxLength').should.equal(6)

    await otp.styleOf('input', 'position').should.equal('absolute')
    // its text is transparent
    await otp.styleOf('input', 'color').should.equal('rgba(0, 0, 0, 0)')
    await otp.styleOf('input', 'caret-color').should.equal('rgba(0, 0, 0, 0)')
    await otp.styleOf('element', 'pointer-events').should.equal('none')
    // only the input takes the pointer
    await otp.styleOf('input', 'pointer-events').should.equal('all')
    const box = await otp.boxOf()
    const over = await otp.boxOf('input')
    // it lies over the slots
    await the([over.left, over.top]).should.eql([box.left, box.top])
    await the(otp.element.style.getPropertyValue('--root-height')).should.equal(
      `${otp.input.clientHeight}px`,
    )
    await a11yAudit()
  })

  test('typing fills the slots, and the active slot follows the caret', async function () {
    const completed: string[] = []
    const changes: string[] = []
    const complete = (value: string) => completed.push(value)
    const change = (value: string) => changes.push(value)
    await render(
      <template>
        <InputOTP @maxLength={{4}} @onComplete={{complete}} @onValueChange={{change}} as |otp|>
          {{#each otp.slots as |slot|}}
            <otp.Slot @index={{slot.index}} as |s|>
              {{s.char}}{{#if s.hasFakeCaret}}<span data-test-jn-part="caret">|</span>{{/if}}
            </otp.Slot>
          {{/each}}
          <p data-test-state>{{otp.value}}
            {{if otp.isComplete "complete"}}
            {{if otp.isFocused "focused"}}</p>
        </InputOTP>
      </template>,
    )
    const otp = new InputOTPHarness()
    // no slot is active without focus
    await otp.read('activeIndex').should.equal(null)

    await otp.focus()
    await otp.read('activeIndex').should.equal(0)
    // an empty active slot draws the caret
    await otp.read('hasCaret', 0).should.be.true()
    await fixture('state').textOf().should.equal('focused')

    await otp.typeIn('12')
    await otp.read('chars').should.eql(['1', '2', '|', ''])
    await otp.read('activeIndex').should.equal(2)
    await the(changes).should.eql(['1', '12'])
    await otp.attributeOf('input', 'data-input-otp-placeholder-shown').should.be.null()

    await otp.typeIn('34')
    await otp.read('value').should.equal('1234')
    await otp.read('isComplete').should.be.true()
    // complete, the last character is selected
    await otp.read('activeIndexes').should.eql([3])
    await otp.read('hasCaret', 3).should.be.false()
    // @onComplete, once
    await the(completed).should.eql(['1234'])
    await fixture('state').textOf().should.equal('1234 complete focused')

    await otp.typeIn('9')
    // typing replaces the selected character
    await otp.read('value').should.equal('1239')
    // still complete: no second call
    await the(completed).should.eql(['1234'])

    await otp.blur()
    await otp.read('activeIndex').should.equal(null)
    await a11yAudit()
  })

  test('Backspace, Delete, the arrows, Home and End work on one character at a time', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{6}} @defaultValue="123456" aria-label="Code" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const otp = new InputOTPHarness()
    await otp.focus()
    // focus selects the last character
    await otp.read('activeIndexes').should.eql([5])

    await otp.press('Backspace')
    await otp.read('value').should.equal('12345')
    // the caret waits where the next character goes
    await otp.read('activeIndex').should.equal(5)
    await otp.press('Backspace')
    await otp.read('value').should.equal('1234')
    await otp.read('activeIndex').should.equal(4)

    await otp.press('ArrowLeft')
    // left selects the character before
    await otp.read('activeIndexes').should.eql([3])
    await otp.press('ArrowLeft')
    await otp.read('activeIndexes').should.eql([2])
    await otp.typeIn('9')
    // typing over it replaces it
    await otp.read('value').should.equal('1294')
    // and selects the next one
    await otp.read('activeIndexes').should.eql([3])

    await otp.press('ArrowRight')
    // past the last character, it waits for a new one
    await otp.read('activeIndex').should.equal(4)
    await otp.press('Home')
    // Home selects the first
    await otp.read('activeIndexes').should.eql([0])
    await otp.press('Delete')
    await otp.read('value').should.equal('294')
    await otp.press('End')
    await otp.read('activeIndex').should.equal(3)
    await a11yAudit()
  })

  test('a click on a slot puts the caret where the browser does: after the code', async function () {
    await render(
      <template>
        <InputOTP @name="full" @maxLength={{4}} @defaultValue="1234" aria-label="Full" as |otp|>
          <div style="display: flex">
            {{#each otp.slots as |slot|}}
              <otp.Slot @index={{slot.index}} style="width: 40px; height: 40px" />
            {{/each}}
          </div>
        </InputOTP>
        <InputOTP @name="part" @maxLength={{4}} @defaultValue="12" aria-label="Part" as |otp|>
          <div style="display: flex">
            {{#each otp.slots as |slot|}}
              <otp.Slot @index={{slot.index}} style="width: 40px; height: 40px" />
            {{/each}}
          </div>
        </InputOTP>
      </template>,
    )
    // The input's text is squeezed into a sliver at its start, so a click anywhere over the
    // slots lands after it, as on ui.shadcn.com: the slot a click is over doesn't choose.
    const full = new InputOTPHarness('full')
    await full.clickSlot(1)
    // a click focuses the input
    await full.read('isFocused').should.be.true()
    // complete, it selects the last character
    await full.read('activeIndexes').should.eql([3])
    await full.press('ArrowLeft')
    await full.press('ArrowLeft')
    // the arrows reach the others
    await full.read('activeIndexes').should.eql([1])
    await full.clickSlot(2)
    // a click goes back to the last
    await full.read('activeIndexes').should.eql([3])

    const part = new InputOTPHarness('part')
    await part.clickSlot(1)
    // where the next character goes
    await part.read('activeIndex').should.equal(2)
    await part.typeIn('3')
    // so typing adds one
    await part.read('value').should.equal('123')
    await a11yAudit()
  })

  test('right to left, the arrows turn round, as the slots run from the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <InputOTP @maxLength={{4}} @defaultValue="1234" aria-label="Code" as |otp|>
            <div style="display: flex">
              {{#each otp.slots as |slot|}}
                <otp.Slot @index={{slot.index}} style="width: 40px; height: 40px" />
              {{/each}}
            </div>
          </InputOTP>
        </DirectionProvider>
      </template>,
    )
    const otp = new InputOTPHarness()
    const left = async (index: number) => (await otp.boxOf(otp.slot(index))).left
    // the first slot is on the right
    await the(await left(0)).should.be.above(await left(3))

    await otp.focus()
    // focus selects the last character, on the left
    await otp.read('activeIndexes').should.eql([3])
    await otp.press('ArrowLeft')
    // nothing is further left
    await otp.read('activeIndexes').should.eql([3])
    await otp.press('ArrowRight')
    // right selects the one to its right, before it
    await otp.read('activeIndexes').should.eql([2])
    await the(await left(2)).should.be.above(await left(3))
    await otp.press('ArrowRight')
    await otp.press('ArrowRight')
    await otp.read('activeIndexes').should.eql([0])
    await otp.press('ArrowRight')
    // nothing is further right
    await otp.read('activeIndexes').should.eql([0])
    await otp.press('ArrowLeft')
    // left selects the next one, on its left
    await otp.read('activeIndexes').should.eql([1])
    await otp.typeIn('9')
    // typing replaces it
    await otp.read('value').should.equal('1934')
    // and moves on, to the left
    await otp.read('activeIndexes').should.eql([2])
    await otp.press('Home')
    // Home selects the first, on the right
    await otp.read('activeIndexes').should.eql([0])
    await otp.press('End')
    // End the last
    await otp.read('activeIndexes').should.eql([3])
    await otp.press('Backspace')
    await otp.press('ArrowRight')
    // from where the next character goes, too
    await otp.read('activeIndexes').should.eql([2])
    await otp.press('ArrowLeft')
    await otp.read('activeIndex').should.equal(3)
    await a11yAudit()
  })

  test('uncontrolled from @defaultValue, or controlled with @value', async function () {
    class State {
      @tracked code = '12'
    }
    const state = new State()
    const heard: string[] = []
    const setCode = (value: string) => {
      heard.push(value)
      state.code = value.toUpperCase()
    }
    await render(
      <template>
        <InputOTP @name="own" @maxLength={{4}} @defaultValue="98" aria-label="Own" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
        <InputOTP
          @name="theirs"
          @maxLength={{4}}
          @value={{state.code}}
          @onValueChange={{setCode}}
          inputmode="text"
          aria-label="Theirs"
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const own = new InputOTPHarness('own')
    await own.read('value').should.equal('98')
    await own.typeIn('7')
    await own.read('chars').should.eql(['9', '8', '7', ''])

    const theirs = new InputOTPHarness('theirs')
    await theirs.read('chars').should.eql(['1', '2', '', ''])
    await theirs.typeIn('ab')
    // it tells @onValueChange each change
    await the(heard).should.eql(['12a', '12Ab'])
    // and shows the code the caller keeps
    await theirs.read('value').should.equal('12AB')
    state.code = ''
    await settled()
    // it follows @value
    await theirs.read('chars').should.eql(['', '', '', ''])
    // its attributes win
    await theirs.attributeOf('input', 'inputmode').should.equal('text')
    await a11yAudit()
  })

  test('@onComplete when the caller completes the code too', async function () {
    class State {
      @tracked code = ''
    }
    const state = new State()
    const completed: string[] = []
    const complete = (value: string) => completed.push(value)
    await render(
      <template>
        <InputOTP
          @maxLength={{3}}
          @value={{state.code}}
          @onComplete={{complete}}
          aria-label="Code"
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    state.code = '123'
    await settled()
    await the(completed).should.eql(['123'])
    await the(new InputOTPHarness().chars).should.eql(['1', '2', '3'])
    await a11yAudit()
  })

  test('a @pattern with the g flag takes each character that matches', async function () {
    const pattern = /^\d+$/g
    await render(
      <template>
        <InputOTP @name="digits" @maxLength={{4}} @pattern={{pattern}} aria-label="Digits" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const digits = new InputOTPHarness('digits')
    await digits.typeIn('1a234')
    await digits.read('value').should.equal('1234')
  })

  test('@pattern refuses what it does not match', async function () {
    const inputs: string[] = []
    const heard = (event: Event) => inputs.push((event.target as HTMLInputElement).value)
    await render(
      <template>
        <InputOTP
          @name="digits"
          @maxLength={{4}}
          @pattern={{REGEXP_ONLY_DIGITS}}
          aria-label="Digits"
          {{on "input" heard}}
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
        <InputOTP
          @name="mixed"
          @maxLength={{4}}
          @pattern={{REGEXP_ONLY_DIGITS_AND_CHARS}}
          aria-label="Mixed"
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const digits = new InputOTPHarness('digits')
    await digits.attributeOf('input', 'pattern').should.equal(REGEXP_ONLY_DIGITS)
    await digits.typeIn('1a2')
    // the letter is refused
    await digits.read('value').should.equal('12')
    // and nothing else hears it
    await the(inputs).should.eql(['1', '12'])
    await digits.fillIn('12-4')
    await digits.read('value').should.equal('12')

    const mixed = new InputOTPHarness('mixed')
    await mixed.typeIn('a1B2')
    await mixed.read('value').should.equal('a1B2')
    await the(new RegExp(REGEXP_ONLY_CHARS).test('abc')).should.be.true()
    await the(new RegExp(REGEXP_ONLY_CHARS).test('ab1')).should.be.false()
    await a11yAudit()
  })

  test('a paste goes into the selection, through @pasteTransformer, cut to its length', async function () {
    const inputs: string[] = []
    const heard = (event: Event) => inputs.push((event as InputEvent).inputType)
    const strip = (pasted: string) => pasted.replace(/-/g, '')
    await render(
      <template>
        <InputOTP
          @name="plain"
          @maxLength={{6}}
          @pattern={{REGEXP_ONLY_DIGITS}}
          aria-label="Plain"
          {{on "input" heard}}
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
        <InputOTP
          @name="dashes"
          @maxLength={{6}}
          @pattern={{REGEXP_ONLY_DIGITS}}
          @pasteTransformer={{strip}}
          aria-label="Dashes"
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const plain = new InputOTPHarness('plain')
    await plain.typeIn('1')
    await plain.paste('23456789')
    // after the caret, cut to @maxLength
    await plain.read('value').should.equal('123456')
    await plain.read('activeIndexes').should.eql([5])
    // an input event, as a paste fires
    await the(inputs).should.eql(['insertText', 'insertFromPaste'])
    await plain.paste('7')
    // over the selected character
    await plain.read('value').should.equal('123457')
    await plain.paste('a')
    // a paste the pattern refuses changes nothing
    await plain.read('value').should.equal('123457')

    const dashes = new InputOTPHarness('dashes')
    await dashes.paste('123-456')
    // @pasteTransformer strips the dash
    await dashes.read('value').should.equal('123456')
    await dashes.read('isComplete').should.be.true()
    await a11yAudit()
  })

  test("the browser's autofill puts the whole code in at once", async function () {
    const completed: string[] = []
    const complete = (value: string) => completed.push(value)
    await render(
      <template>
        <InputOTP
          @maxLength={{6}}
          @pattern={{REGEXP_ONLY_DIGITS}}
          @onComplete={{complete}}
          aria-label="Code"
          as |otp|
        >
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const otp = new InputOTPHarness()
    await otp.autofill('1234567')
    // cut to @maxLength
    await otp.read('chars').should.eql(['1', '2', '3', '4', '5', '6'])
    await the(completed).should.eql(['123456'])
    // it leaves focus alone
    await otp.read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('it names itself only when nothing else does, and @label names it always', async function () {
    await render(
      <template>
        <label for="labelled" data-test-label>Verification code</label>
        <InputOTP @name="labelled" @maxLength={{4}} id="labelled" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
        <InputOTP @name="aria" @maxLength={{4}} aria-label="PIN" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
        <InputOTP @name="translated" @maxLength={{4}} @label="رمز التحقق" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
        <p id="hint">Sent to your phone.</p>
        <InputOTP @name="described" @maxLength={{4}} aria-describedby="hint" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
        </InputOTP>
      </template>,
    )
    const labelled = new InputOTPHarness('labelled')
    await labelled.read('label').should.equal('Verification code')
    await labelled.attributeOf('input', 'aria-label').should.be.null()
    await fixture('label').locate().click()
    // its label focuses it
    await labelled.read('isFocused').should.be.true()
    await the(new InputOTPHarness('aria').label).should.equal('PIN')
    await the(new InputOTPHarness('translated').label).should.equal('رمز التحقق')
    const described = new InputOTPHarness('described')
    await described.read('label').should.equal('One-time password')
    await described.read('description').should.equal('Sent to your phone.')
    await a11yAudit()
  })

  test('@placeholder shows a character a slot while the code is empty', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{3}} @placeholder="○○○" aria-label="Code" as |otp|>
          {{#each otp.slots as |slot|}}
            <otp.Slot @index={{slot.index}} as |s|>{{if s.char s.char s.placeholderChar}}</otp.Slot>
          {{/each}}
        </InputOTP>
      </template>,
    )
    const otp = new InputOTPHarness()
    await otp.attributeOf('input', 'aria-placeholder').should.equal('○○○')
    await otp.attributeOf('input', 'placeholder').should.be.null()
    await otp.read('chars').should.eql(['○', '○', '○'])
    await otp.typeIn('1')
    // gone once there is a character
    await otp.read('chars').should.eql(['1', '', ''])
    await a11yAudit()
  })

  test('in a form: its name submits the code, reset puts it back, and @autoSubmit', async function () {
    const submitted: string[] = []
    const submit = (event: SubmitEvent) => {
      event.preventDefault()
      const data = new FormData(event.target as HTMLFormElement)
      submitted.push(String(data.get('code')))
    }
    await render(
      <template>
        <form data-test-form {{on "submit" submit}}>
          <InputOTP
            @name="otp"
            @maxLength={{4}}
            @defaultValue="12"
            @pattern={{REGEXP_ONLY_DIGITS}}
            @autoSubmit={{true}}
            name="code"
            required
            aria-label="Code"
            as |otp|
          >
            {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
          </InputOTP>
          <button type="reset" data-test-reset>Reset</button>
        </form>
      </template>,
    )
    const otp = new InputOTPHarness('otp')
    await otp.read('isRequired').should.be.true()
    await otp.typeIn('3')
    // not yet complete
    await the(submitted).should.eql([])
    await otp.typeIn('4')
    // complete, it submits the form
    await the(submitted).should.eql(['1234'])

    await fixture('reset').locate().click()
    // a reset puts back the code it started with
    await otp.read('value').should.equal('12')
    await otp.read('chars').should.eql(['1', '2', '', ''])

    const verify = fixture('form').element as HTMLFormElement
    await fillOTP('', verify)
    // required: an empty code is invalid
    await the(verify.checkValidity()).should.be.false()
    await fillOTP('5678', verify)
    // fillOTP, as in ember-primitives
    await otp.read('value').should.equal('5678')
    await a11yAudit()
  })

  test('disabled: no focus, no hover', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <InputOTP @maxLength={{4}} @defaultValue="1234" disabled aria-label="Code" as |otp|>
          {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
          <span data-test-hover>{{if otp.isHovering "hover"}}</span>
        </InputOTP>
        <button type="button" data-test-after>After</button>
      </template>,
    )
    const otp = new InputOTPHarness()
    await otp.read('isDisabled').should.be.true()
    await fixture('before').locate().click()
    await tab()
    // Tab skips it
    await fixture('after').isFocusedAt().should.be.true()
    otp.input.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }))
    await settled()
    await fixture('hover').textOf().should.equal('')
    await a11yAudit()
  })

  test('hovering, and reaching past the slots for a password manager', async function () {
    await render(
      <template>
        <div style="width: 200px">
          <InputOTP @name="reach" @maxLength={{4}} aria-label="Reach" as |otp|>
            <div style="display: flex">
              {{#each otp.slots as |slot|}}
                <otp.Slot @index={{slot.index}} style="width: 50px; height: 40px" />
              {{/each}}
            </div>
            <span data-test-hover>{{if otp.isHovering "hover"}}</span>
          </InputOTP>
          <InputOTP
            @name="still"
            @maxLength={{4}}
            @pushPasswordManagerStrategy="none"
            @textAlign="center"
            aria-label="Still"
            as |otp|
          >
            {{#each otp.slots as |slot|}}<otp.Slot @index={{slot.index}} />{{/each}}
          </InputOTP>
        </div>
      </template>,
    )
    const reach = new InputOTPHarness('reach')
    const takesThePointer = (x: number, y: number) =>
      document.elementFromPoint(x, y) === reach.input
    reach.input.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }))
    await settled()
    await fixture('hover').textOf().should.equal('hover')
    reach.input.dispatchEvent(new MouseEvent('mouseleave'))
    await settled()
    await fixture('hover').textOf().should.equal('')

    // Computed widths: the test container is scaled, and these are layout sizes.
    const width = (element: Element) => Number.parseFloat(getComputedStyle(element).width)
    // as wide as the slots
    await the(width(reach.input)).should.equal(width(reach.element))
    await reach.focus()
    // focused, 40px wider
    await the(width(reach.input)).should.equal(width(reach.element) + 40)
    // clipped there
    await the(reach.input.style.clipPath).should.equal('inset(0px 40px 0px 0px)')
    await reach.blur()
    const box = await reach.boxOf()
    const middle = box.top + box.height / 2
    // it takes the pointer at the first slot
    await the(takesThePointer(box.left + 1, middle)).should.be.true()
    // and at the last
    await the(takesThePointer(box.right - 1, middle)).should.be.true()
    // but not past it
    await the(takesThePointer(box.right + 5, middle)).should.be.false()

    const still = new InputOTPHarness('still')
    await still.focus()
    // @pushPasswordManagerStrategy='none' doesn't
    await the(width(still.input)).should.equal(width(still.element))
    await still.styleOf('input', 'text-align').should.equal('center')
    await a11yAudit()
  })

  test('right to left, it reaches past the slots on the left, and every slot takes a click', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 200px">
            <InputOTP @maxLength={{4}} @defaultValue="1234" aria-label="Code" as |otp|>
              <div style="display: flex">
                {{#each otp.slots as |slot|}}
                  <otp.Slot @index={{slot.index}} style="width: 50px; height: 40px" />
                {{/each}}
              </div>
            </InputOTP>
          </div>
        </DirectionProvider>
      </template>,
    )
    const otp = new InputOTPHarness()
    const width = (element: Element) => Number.parseFloat(getComputedStyle(element).width)
    const takesThePointer = (x: number, y: number) => document.elementFromPoint(x, y) === otp.input
    await otp.focus()
    await otp.blur()
    // 40px wider
    await the(width(otp.input)).should.equal(width(otp.element) + 40)
    // clipped on the left
    await the(otp.input.style.clipPath).should.equal('inset(0px 0px 0px 40px)')
    const box = await otp.boxOf()
    const input = await otp.boxOf('input')
    // it reaches left, past the last slot
    await the(Math.abs(input.right - box.right)).should.be.below(0.5)
    await the(input.left).should.be.below(box.left)
    for (const slot of otp.slots) {
      const { left, top, width: wide, height } = await otp.boxOf(slot)
      // each slot takes a click
      await the(takesThePointer(left + wide / 2, top + height / 2)).should.be.true()
    }
    const middle = box.top + box.height / 2
    // the first slot, to its right edge
    await the(takesThePointer(box.right - 1, middle)).should.be.true()
    // but nothing past the last
    await the(takesThePointer(box.left - 5, middle)).should.be.false()

    await otp.clickSlot(0)
    // a click on the first slot focuses it
    await otp.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('without a block for its slots, each shows its character', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{2}} @defaultValue="42" aria-label="Code" as |otp|>
          <otp.Slot @index={{0}} />
          <otp.Slot @index={{1}} />
          <otp.Slot @index={{2}} />
        </InputOTP>
      </template>,
    )
    const otp = new InputOTPHarness()
    await otp.read('chars').should.eql(['4', '2', ''])
    // a slot past the end
    await otp.attributeOf(otp.slot(2), 'data-active').should.be.null()
    await otp.read('isComplete').should.be.true()
    await a11yAudit()
  })
})
