import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { finishTransitions, shadowReach } from 'test-app/tests/helpers/shadow'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Asterisk } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { InputOTP, REGEXP_ONLY_DIGITS, REGEXP_ONLY_DIGITS_AND_CHARS } from '@ember-joinery/ember'
import { tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { OTPHarness } from 'test-app/tests/helpers/harnesses/components/input-otp'

const px = (value: string) => Number.parseFloat(value)

module('Integration | components | input-otp', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's slots, groups and separator, with their classes and data attributes", async function () {
    await render(
      <template>
        <InputOTP @maxLength={{6}} @name="code" as |otp|>
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
            <otp.Slot @index={{2}} />
          </otp.Group>
          <otp.Separator />
          <otp.Group>
            <otp.Slot @index={{3}} />
            <otp.Slot @index={{4}} />
            <otp.Slot @index={{5}} />
          </otp.Group>
        </InputOTP>
      </template>,
    )
    const otp = new OTPHarness('code')
    await otp.classesOf('element').should.include('jn-input-otp-container')
    // upstream's never resolves its container's class
    await otp.classesOf('element').should.not.include('jn-input-otp')
    await otp.classesOf('input').should.include('jn-input-otp-input')
    await otp.attributeOf('input', 'data-slot').should.equal('input-otp')
    await otp.attributeOf('input', 'spellcheck').should.equal('false')
    await otp.attributeOf('input', 'autocomplete').should.equal('one-time-code')
    await otp.attributeOf('input', 'maxlength').should.equal('6')
    await otp.read('groups').should.have.length(2)
    const group = otp.groups[0]!
    await otp.classesOf(group).should.include('jn-input-otp-group')
    await otp.attributeOf(group, 'data-slot').should.equal('input-otp-group')
    await otp.read('slots').should.have.length(6)
    await otp.classesOf(otp.slot(0)).should.include('jn-input-otp-slot')
    await otp.attributeOf(otp.slot(0), 'data-slot').should.equal('input-otp-slot')
    await otp.attributeOf(otp.slot(0), 'data-active').should.equal('false')
    const separator = otp.separators[0]!
    await otp.classesOf(separator).should.include('jn-input-otp-separator')
    await otp.attributeOf(separator, 'role').should.equal('separator')
    await otp.attributeOf(separator, 'data-slot').should.equal('input-otp-separator')
    await otp.classesOf('separatorIcon').should.include('lucide')
    // lucide's minus
    await otp.attributeOf('separatorPath', 'd').should.equal('M5 12h14')
    await otp.read('label').should.equal('One-time password')
    await a11yAudit()
  })

  test('its style sheet draws the slots as one field per group, and the caret', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{4}} as |otp|>
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
          </otp.Group>
          <otp.Separator />
          <otp.Group>
            <otp.Slot @index={{2}} />
            <otp.Slot @index={{3}} />
          </otp.Group>
        </InputOTP>
      </template>,
    )
    const otp = new OTPHarness()
    await otp.styleOf('element', 'display').should.equal('flex')
    await otp.styleOf('element', 'align-items').should.equal('center')
    // no gap, as upstream's unresolved class
    await otp.styleOf('element', 'column-gap').should.equal('normal')

    const first = otp.slot(0)
    const second = otp.slot(1)
    // size-8
    await otp.styleOf(first, 'width').should.equal('32px')
    await otp.styleOf(first, 'height').should.equal('32px')
    await otp.styleOf(first, 'display').should.equal('flex')
    // text-sm
    await otp.styleOf(first, 'font-size').should.equal('14px')
    // first:border-s
    await otp.styleOf(first, 'border-left-width').should.equal('1px')
    // first:rounded-s-lg, the theme's --radius
    await otp.styleOf(first, 'border-top-left-radius').should.equal('10px')
    // the next shares its border
    await otp.styleOf(second, 'border-left-width').should.equal('0px')
    // border-e
    await otp.styleOf(second, 'border-right-width').should.equal('1px')
    // last:rounded-e-lg
    await otp.styleOf(second, 'border-top-right-radius').should.equal('10px')
    await otp.styleOf(otp.groups[0]!, 'display').should.equal('flex')
    // the separator's icon is size-4
    await otp.styleOf('separatorIcon', 'width').should.equal('16px')

    await otp.focus()
    finishTransitions(otp.slot(0))
    await otp.attributeOf(otp.slot(0), 'data-active').should.equal('true')
    // the active slot has a ring: ring-3
    await the(shadowReach(otp.slot(0))).should.equal(3)
    // the others none
    await the(shadowReach(otp.slot(1))).should.equal(0)
    // and the ring colour
    await otp
      .styleOf(otp.slot(0), 'border-top-color')
      .should.not.equal(await otp.styleOf(otp.slot(1), 'border-top-color'))
    // above its neighbours
    await otp.styleOf(otp.slot(0), 'z-index').should.equal('10')
    await otp.read('hasCaret', 0).should.be.true()
    // a 1px caret
    await otp.styleOf(otp.caretLine(0), 'width').should.equal('1px')
    // h-4
    await otp.styleOf(otp.caretLine(0), 'height').should.equal('16px')
    await otp.styleOf(otp.caretLine(0), 'animation-name').should.equal('caret-blink')
    await otp.styleOf(otp.slotChild(0), 'position').should.equal('absolute')

    await otp.typeIn('1')
    // a filled slot has no caret
    await otp.read('hasCaret', 0).should.be.false()
    await otp.read('hasCaret', 1).should.be.true()
    await a11yAudit()
  })

  test('aria-invalid on the slots rings them and their group', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{2}} @defaultValue="00" as |otp|>
          <otp.Group>
            <otp.Slot @index={{0}} aria-invalid="true" />
            <otp.Slot @index={{1}} aria-invalid="true" />
          </otp.Group>
        </InputOTP>
        <InputOTP @name="fine" @maxLength={{2}} @defaultValue="00" as |otp|>
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
          </otp.Group>
        </InputOTP>
      </template>,
    )
    const invalid = new OTPHarness()
    const fine = new OTPHarness('fine')
    await invalid.read('isInvalid').should.be.true()
    await fine.read('isInvalid').should.be.false()
    // aria-invalid:border-destructive
    await invalid
      .styleOf(invalid.slot(0), 'border-top-color')
      .should.not.equal(await fine.styleOf(fine.slot(0), 'border-top-color'))
    // its group rings: has-aria-invalid:ring-3
    await the(shadowReach(invalid.groups[0]!)).should.equal(3)
    await the(shadowReach(fine.groups[0]!)).should.equal(0)
    await a11yAudit()
  })

  test('disabled dims it and leaves the tab order', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{2}} @defaultValue="12" disabled as |otp|>
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
          </otp.Group>
        </InputOTP>
        <button type="button" data-test-next>Next</button>
      </template>,
    )
    const otp = new OTPHarness()
    await otp.read('isDisabled').should.be.true()
    // has-disabled:opacity-50
    await otp.styleOf('element', 'opacity').should.equal('0.5')
    await otp.styleOf('input', 'cursor').should.equal('not-allowed')
    await tab()
    await new FixtureHarness('next').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('controlled and uncontrolled, with a pattern', async function () {
    class State {
      @tracked code = ''
    }
    const state = new State()
    const setCode = (value: string) => (state.code = value)
    await render(
      <template>
        <InputOTP
          @name="theirs"
          @maxLength={{4}}
          @value={{state.code}}
          @onValueChange={{setCode}}
          @pattern={{REGEXP_ONLY_DIGITS}}
          as |otp|
        >
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
            <otp.Slot @index={{2}} />
            <otp.Slot @index={{3}} />
          </otp.Group>
          <p data-test-entered>{{otp.value}}</p>
        </InputOTP>
        <InputOTP
          @name="own"
          @maxLength={{4}}
          @defaultValue="a1"
          @pattern={{REGEXP_ONLY_DIGITS_AND_CHARS}}
          as |otp|
        >
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
            <otp.Slot @index={{2}} />
            <otp.Slot @index={{3}} />
          </otp.Group>
        </InputOTP>
      </template>,
    )
    const theirs = new OTPHarness('theirs')
    await theirs.typeIn('1x2')
    // the pattern refuses the letter
    await the(state.code).should.equal('12')
    await new FixtureHarness('entered').textOf().should.equal('12')
    state.code = '9876'
    await settled()
    await theirs.read('chars').should.eql(['9', '8', '7', '6'])

    const own = new OTPHarness('own')
    await own.paste('B2')
    await own.read('chars').should.eql(['a', '1', 'B', '2'])
    await a11yAudit()
  })

  test('the group and separator modifiers make your own elements those parts', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{2}} as |otp|>
          <otp.Group data-case="component"><otp.Slot @index={{0}} /></otp.Group>
          <section {{otp.group}} data-case="modifier"><otp.Slot @index={{1}} /></section>
          <otp.Separator data-case="separator-component" />
          <div {{otp.separator}} data-case="separator-modifier">·</div>
        </InputOTP>
      </template>,
    )
    const otp = new OTPHarness()
    await the(rendering(FixtureHarness.byCase('component').element)).should.eql(
      rendering(FixtureHarness.byCase('modifier').element),
    )
    await the(rendering(FixtureHarness.byCase('separator-component').element)).should.eql(
      rendering(FixtureHarness.byCase('separator-modifier').element),
    )
    await otp.read('groups').should.have.length(2)
    await rerender()
    await a11yAudit()
  })

  test('@as renders a group, a slot or a separator as another tag', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{2}} as |otp|>
          <otp.Group @as="span"><otp.Slot @as="span" @index={{0}} /></otp.Group>
          <otp.Separator @as="span" />
          <otp.Group><otp.Slot @index={{1}} /></otp.Group>
        </InputOTP>
      </template>,
    )
    const otp = new OTPHarness()
    await otp.tagNameOf(otp.groups[0]!).should.equal('span')
    await otp.classesOf(otp.groups[0]!).should.include('jn-input-otp-group')
    await otp.tagNameOf(otp.slot(0)).should.equal('span')
    await otp.classesOf(otp.slot(0)).should.include('jn-input-otp-slot')
    await otp.tagNameOf(otp.slot(1)).should.equal('div')
    const separator = otp.separators[0]!
    await otp.tagNameOf(separator).should.equal('span')
    await otp.classesOf(separator).should.include('jn-input-otp-separator')
    await otp.attributeOf(separator, 'role').should.equal('separator')
    await otp.typeIn('4')
    await otp.read('chars').should.eql(['4', ''])
    await a11yAudit()
  })

  test('a separator takes an icon of your own', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{2}} as |otp|>
          <otp.Group><otp.Slot @index={{0}} /></otp.Group>
          <otp.Separator @icon={{Asterisk}} />
          <otp.Group><otp.Slot @index={{1}} /></otp.Group>
        </InputOTP>
      </template>,
    )
    const otp = new OTPHarness()
    await otp.read('separatorIconCount').should.equal(1)
    // lucide's asterisk
    await otp.read('separatorPathCount').should.equal(3)
    await a11yAudit()
  })

  test('RTL: the slots run right to left, and the rounded ends follow', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <InputOTP @maxLength={{3}} @defaultValue="123" @label="رمز التحقق" as |otp|>
            <otp.Group>
              <otp.Slot @index={{0}} />
              <otp.Slot @index={{1}} />
              <otp.Slot @index={{2}} />
            </otp.Group>
          </InputOTP>
        </DirectionProvider>
      </template>,
    )
    const otp = new OTPHarness()
    const first = await otp.boxOf(otp.slot(0))
    const last = await otp.boxOf(otp.slot(2))
    // the first slot is on the right
    await the(first.left).should.be.above(last.left)
    // first:rounded-s-lg, on the right
    await otp.styleOf(otp.slot(0), 'border-top-right-radius').should.equal('10px')
    // first:border-s, on the right
    await the(px(await otp.styleOf(otp.slot(0), 'border-right-width'))).should.equal(1)
    await otp.read('label').should.equal('رمز التحقق')

    await otp.focus()
    // focus selects the last character, on the left
    await otp.read('activeIndexes').should.eql([2])
    await otp.press('ArrowRight')
    // ArrowRight selects the one to its right
    await otp.read('activeIndexes').should.eql([1])
    await otp.press('ArrowRight')
    await otp.read('activeIndexes').should.eql([0])
    await otp.press('ArrowLeft')
    // ArrowLeft the one to its left
    await otp.read('activeIndexes').should.eql([1])

    // Once it has had focus, the input reaches past the last slot, on the left, for a password
    // manager's badge, and still takes the pointer over every slot, the first one on the right.
    await otp.blur()
    for (const slot of otp.slots) {
      const { left, top, width, height } = await otp.boxOf(slot)
      // each slot takes a click
      await the(document.elementFromPoint(left + width / 2, top + height / 2)).should.equal(
        otp.input,
      )
    }

    // As in Chromium: a click that focuses it leaves the last character selected, as focus
    // selects it; once it has focus, a click puts the caret at the start of the sliver of text,
    // so it selects the first character, whichever slot it is over.
    await otp.clickSlot(1)
    // a click that focuses it selects as focus does
    await otp.read('activeIndexes').should.eql([2])
    await otp.clickSlot(1)
    // a click once it has focus selects the first
    await otp.read('activeIndexes').should.eql([0])
    await a11yAudit()
  })

  test('a click on a slot puts the caret after the code, as on ui.shadcn.com', async function () {
    await render(
      <template>
        <InputOTP @maxLength={{6}} @defaultValue="123456" as |otp|>
          <otp.Group>
            <otp.Slot @index={{0}} />
            <otp.Slot @index={{1}} />
            <otp.Slot @index={{2}} />
          </otp.Group>
          <otp.Separator />
          <otp.Group>
            <otp.Slot @index={{3}} />
            <otp.Slot @index={{4}} />
            <otp.Slot @index={{5}} />
          </otp.Group>
        </InputOTP>
      </template>,
    )
    // The input's text is squeezed under the first slot, so a click on any other lands after
    // the code, and selects its last character, whichever slot it is over.
    const otp = new OTPHarness()
    for (const index of [1, 2, 3, 4, 5]) {
      await otp.clickSlot(index)
      // a click on the slot selects the last
      await otp.read('activeIndexes').should.eql([5])
    }
    await otp.typeIn('7')
    // so typing replaces the last character
    await otp.read('value').should.equal('123457')
    await a11yAudit()
  })
})
