import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Minus, X } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Checkbox } from '@ember-joinery/ember'
import type { CheckedState } from '@ember-joinery/primitives/checkbox'
import { IconHarness, pressKey, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Box } from 'test-app/tests/helpers/harnesses/components/checkbox'

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

module('Integration | components | checkbox', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's classes and slots, and its mark only while checked", async function () {
    await render(
      <template>
        <Checkbox @name="terms" id="terms" />
        <label for="terms">Accept terms and conditions</label>
        <Checkbox @name="news" @defaultChecked={{true}} aria-label="Newsletter" />
      </template>,
    )
    const terms = new Box('terms')
    await terms.tagNameOf('element').should.equal('button')
    await terms.classesOf('element').should.include('jn-checkbox')
    // the marker upstream's labels look for
    await terms.classesOf('element').should.include('peer')
    await terms.attributeOf('element', 'data-slot').should.equal('checkbox')
    await terms.attributeOf('element', 'role').should.equal('checkbox')
    await terms.attributeOf('element', 'data-state').should.equal('unchecked')
    await terms.attributeOf('element', 'data-test-jn').should.equal('checkbox')
    await terms.read('indicator').should.be.null()
    await terms.read('label').should.equal('Accept terms and conditions')

    const news = new Box('news')
    await news.classesOf('indicator').should.include('jn-checkbox-indicator')
    await news.attributeOf('indicator', 'data-slot').should.equal('checkbox-indicator')
    await news.attributeOf('indicator', 'data-state').should.equal('checked')
    const check = news.find(IconHarness)
    // the check mark is hidden from assistive technology
    await the(check.isDecorative).should.be.true()
    await check.classesOf('element').should.include('lucide')
    await a11yAudit()
  })

  test('its style sheet sizes and colours it, without Tailwind', async function () {
    await render(
      <template>
        <Checkbox @name="off" aria-label="Off" />
        <Checkbox @name="on" @defaultChecked={{true}} aria-label="On" />
        <Checkbox @name="invalid" aria-invalid="true" aria-label="Invalid" />
        <Checkbox @name="disabled" @disabled={{true}} aria-label="Disabled" />
      </template>,
    )
    const style = (name: string, property: string, pseudo?: string) =>
      new Box(name).styleOf('element', property, pseudo)
    // size-4
    await style('off', 'width').should.equal('16px')
    await style('off', 'height').should.equal('16px')
    await style('off', 'box-sizing').should.equal('border-box')
    await style('off', 'border-top-width').should.equal('1px')
    // rounded-[4px]
    await style('off', 'border-top-left-radius').should.equal('4px')
    // border-input
    await style('off', 'border-top-color').should.equal(resolved('var(--input)'))
    await style('off', 'position').should.equal('relative')
    await style('off', 'flex-shrink').should.equal('0')

    // data-checked:bg-primary
    await style('on', 'background-color').should.equal(resolved('var(--primary)'))
    await style('on', 'border-top-color').should.equal(resolved('var(--primary)'))
    await style('on', 'color').should.equal(resolved('var(--primary-foreground)'))
    // [&>svg]:size-3.5
    await new Box('on').styleOf('mark', 'width').should.equal('14px')

    // aria-invalid:border-destructive
    await style('invalid', 'border-top-color').should.equal(resolved('var(--destructive)'))
    // disabled:opacity-50
    await style('disabled', 'opacity').should.equal('0.5')
    await style('disabled', 'cursor').should.equal('not-allowed')

    // a larger target, after:absolute
    await style('off', 'position', '::after').should.equal('absolute')
    // after:-inset-x-3
    await style('off', 'left', '::after').should.equal('-12px')
    // after:-inset-y-2
    await style('off', 'top', '::after').should.equal('-8px')
    await a11yAudit()
  })

  test('controlled, uncontrolled and indeterminate, with icons of your own', async function () {
    class State {
      @tracked checked: CheckedState = 'indeterminate'
    }
    const state = new State()
    const change = (checked: CheckedState) => (state.checked = checked)
    await render(
      <template>
        <Checkbox
          @name="all"
          @checked={{state.checked}}
          @onCheckedChange={{change}}
          @indeterminateIcon={{Minus}}
          aria-label="Select all"
        />
        <Checkbox @name="own" @icon={{X}} @defaultChecked={{true}} aria-label="Own" />
      </template>,
    )
    const all = new Box('all')
    await all.read('isIndeterminate').should.be.true()
    // lucide's minus, while indeterminate
    await all.attributeOf('markPath', 'd').should.equal('M5 12h14')
    await all.click()
    await the(state.checked).should.equal(true)
    // lucide's check, once checked
    await all.attributeOf('markPath', 'd').should.equal('M20 6 9 17l-5-5')
    await all.uncheck()
    await all.read('isChecked').should.be.false()

    const own = new Box('own')
    // lucide's x
    await own.read('markPathCount').should.equal(2)
    await own.toggle()
    await own.read('isChecked').should.be.false()
    await a11yAudit()
  })

  test('without @indeterminateIcon, it shows the check while indeterminate, as upstream', async function () {
    await render(<template><Checkbox @checked="indeterminate" aria-label="Some" /></template>)
    const some = new Box()
    await some.attributeOf('element', 'aria-checked').should.equal('mixed')
    // upstream's CheckIcon
    await some.attributeOf('markPath', 'd').should.equal('M20 6 9 17l-5-5')
    // data-checked styles only the checked state
    await some.styleOf('element', 'background-color').should.not.equal(resolved('var(--primary)'))
    await a11yAudit()
  })

  test('keyboard: Tab reaches it, Enter is cancelled, and a disabled one is passed over', async function () {
    await render(
      <template>
        <Checkbox @name="first" aria-label="First" />
        <Checkbox @name="off" @disabled={{true}} aria-label="Off" />
        <Checkbox @name="last" aria-label="Last" />
      </template>,
    )
    await tab()
    await new Box('first').read('isFocused').should.be.true()
    await the(await pressKey('Enter')).should.be.true()
    await new Box('first').read('isChecked').should.be.false()
    await tab()
    await new Box('last').read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('in a form, name and value go to a hidden checkbox', async function () {
    await render(
      <template>
        <form id="prefs" data-test-prefs>
          <Checkbox @name="disks" name="hard-disks" @defaultChecked={{true}} aria-label="Disks" />
        </form>
      </template>,
    )

    const disks = new Box('disks')
    await disks.attributeOf('input', 'name').should.equal('hard-disks')
    const formElement = new FixtureHarness('prefs').element as HTMLFormElement
    await the([...new FormData(formElement).entries()]).should.eql([['hard-disks', 'on']])
    await disks.click()
    await the([...new FormData(formElement).entries()]).should.eql([])
    await a11yAudit()
  })

  test('RTL: it sits at the inline start of its row, and its mark stays centred', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="display: flex; gap: 8px; width: 200px">
            <Checkbox @name="rtl" id="rtl" @defaultChecked={{true}} />
            <label for="rtl">قبول الشروط والأحكام</label>
          </div>
        </DirectionProvider>
      </template>,
    )
    const box = new Box('rtl')
    const row = await box.boxOf(box.element.parentElement)
    const rect = await box.boxOf()
    // on the right
    await the(Math.round(rect.right)).should.equal(Math.round(row.right))
    const mark = await box.boxOf('mark')
    // the check is centred
    await the(Math.round(mark.left + mark.width / 2)).should.equal(
      Math.round(rect.left + rect.width / 2),
    )
    await box.read('label').should.equal('قبول الشروط والأحكام')
    await a11yAudit()
  })

  test('@as, attributes and the harness', async function (assert) {
    await render(
      <template>
        <Checkbox
          @name="span"
          @as="span"
          tabindex="0"
          class="mine"
          aria-label="Span"
          @required={{true}}
        />
      </template>,
    )
    const span = new Box('span')
    await span.tagNameOf('element').should.equal('span')
    await span.classesOf('element').should.include('mine')
    await span.classesOf('element').should.include('jn-checkbox')
    await span.read('isRequired').should.be.true()
    await span.read('isInvalid').should.be.false()
    await span.read('isDisabled').should.be.false()
    await span.focus()
    await span.read('isFocused').should.be.true()
    await span.blur()
    await span.read('isFocused').should.be.false()
    await span.check()
    await span.read('isChecked').should.be.true()
    await span.check()
    // check() leaves a checked box alone
    await span.read('isChecked').should.be.true()
    assert.throws(() => new Box('missing').element, /no checkbox "missing" found/)
    await a11yAudit()
  })
})
