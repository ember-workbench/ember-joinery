import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Checkbox, type CheckedState } from '@ember-joinery/primitives/checkbox'
import { CheckboxHarness, pressKey, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | checkbox', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a button with the checkbox role, aria-checked and data-state', async function () {
    await render(
      <template>
        <Checkbox @name="terms" aria-label="Accept terms" as |c|>
          <c.Indicator>✓</c.Indicator>
          <span data-test-state>{{if c.isChecked "on" "off"}}</span>
        </Checkbox>
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await terms.tagNameOf('element').should.equal('button')
    await terms.attributeOf('element', 'type').should.equal('button')
    await terms.attributeOf('element', 'role').should.equal('checkbox')
    await terms.attributeOf('element', 'aria-checked').should.equal('false')
    await terms.attributeOf('element', 'data-state').should.equal('unchecked')
    await terms.attributeOf('element', 'value').should.equal('on')
    await terms.attributeOf('element', 'aria-required').should.be.null()
    await terms.attributeOf('element', 'data-disabled').should.be.null()
    await terms.read('state').should.equal('unchecked')
    // the mark renders only while checked
    await terms.read('indicator').should.be.null()
    await terms.read('label').should.equal('Accept terms')
    // it yields its state
    await fixture('state').textOf().should.equal('off')
    // outside a form, no hidden input
    await terms.read('input').should.be.null()
    await a11yAudit()
  })

  test('uncontrolled: a click toggles it from @defaultChecked, and @onCheckedChange hears it', async function () {
    const changes: CheckedState[] = []
    const changed = (checked: CheckedState) => changes.push(checked)
    await render(
      <template>
        <Checkbox
          @name="terms"
          @defaultChecked={{true}}
          @onCheckedChange={{changed}}
          aria-label="Accept terms"
          as |c|
        >
          <c.Indicator>✓</c.Indicator>
        </Checkbox>
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await terms.read('isChecked').should.be.true()
    await terms.attributeOf('indicator', 'data-state').should.equal('checked')
    await terms.textOf('indicator').should.equal('✓')

    await terms.click()
    await terms.read('isChecked').should.be.false()
    await terms.read('indicator').should.be.null()
    await terms.click()
    await terms.read('isChecked').should.be.true()
    await the(changes).should.eql([false, true])
    await a11yAudit()
  })

  test('controlled: @checked decides, and a click only asks for the change', async function () {
    class State {
      @tracked checked: CheckedState = false
      @tracked accept = true
    }
    const state = new State()
    const asked: CheckedState[] = []
    const change = (checked: CheckedState) => {
      asked.push(checked)
      if (state.accept) state.checked = checked
    }
    await render(
      <template>
        <Checkbox
          @name="terms"
          @checked={{state.checked}}
          @onCheckedChange={{change}}
          aria-label="Accept terms"
        />
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await terms.click()
    // the owner took the change
    await terms.read('isChecked').should.be.true()

    state.accept = false
    await terms.click()
    // the owner refused it, so it stays checked
    await terms.read('isChecked').should.be.true()
    await the(asked).should.eql([true, false])

    state.checked = false
    await settled()
    // and it follows @checked
    await terms.read('isChecked').should.be.false()
    await a11yAudit()
  })

  test('indeterminate: aria-checked is mixed, the mark shows, and a click checks it', async function () {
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
          aria-label="Select all"
          as |c|
        >
          <c.Indicator>{{if c.isIndeterminate "–" "✓"}}</c.Indicator>
        </Checkbox>
      </template>,
    )
    const all = new CheckboxHarness('all')
    await all.attributeOf('element', 'aria-checked').should.equal('mixed')
    await all.attributeOf('element', 'data-state').should.equal('indeterminate')
    await all.read('isIndeterminate').should.be.true()
    await all.read('isChecked').should.be.false()
    await all.attributeOf('indicator', 'data-state').should.equal('indeterminate')
    await all.textOf('indicator').should.equal('–')

    await all.click()
    // indeterminate becomes checked, as in Radix
    await the(state.checked).should.equal(true)
    await all.textOf('indicator').should.equal('✓')

    await all.uncheck()
    await all.read('state').should.equal('unchecked')
    state.checked = 'indeterminate'
    await settled()
    await all.uncheck()
    // uncheck() clicks twice from indeterminate
    await all.read('state').should.equal('unchecked')
    await a11yAudit()
  })

  test('keyboard: it is in the tab order, Space toggles it (a native button) and Enter does not', async function () {
    await render(
      <template>
        <button type="button" id="before" data-test-before>Before</button>
        <Checkbox @name="terms" aria-label="Accept terms" />
        <Checkbox @name="off" @disabled={{true}} aria-label="Unavailable" />
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await fixture('before').locate().click()
    await tab()
    // Tab reaches it
    await terms.read('isFocused').should.be.true()
    // a native <button>: the browser clicks it on Space, which toggles it (APG checkbox)
    await the(terms.element instanceof HTMLButtonElement).should.be.true()
    // Enter is cancelled, so the button never clicks
    await the(await pressKey('Enter')).should.be.true()
    await terms.read('isChecked').should.be.false()

    await tab()
    // a disabled checkbox is passed over
    await new CheckboxHarness('off').read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('disabled: it ignores clicks and says so', async function () {
    await render(
      <template>
        <Checkbox @name="off" @disabled={{true}} @defaultChecked={{true}} aria-label="Off" as |c|>
          <c.Indicator>✓</c.Indicator>
        </Checkbox>
      </template>,
    )
    const off = new CheckboxHarness('off')
    await off.read('isDisabled').should.be.true()
    await off.attributeOf('element', 'data-disabled').should.equal('')
    await off.attributeOf('indicator', 'data-disabled').should.equal('')
    await off.click().catch(() => undefined)
    // unchanged
    await off.read('isChecked').should.be.true()
    await a11yAudit()
  })

  test("a listener of the caller's can cancel the toggle", async function () {
    const cancel = (event: Event) => event.preventDefault()
    await render(
      <template>
        <Checkbox @name="terms" aria-label="Accept terms" {{on "click" cancel}} />
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await terms.click()
    await terms.read('isChecked').should.be.false()
    await a11yAudit()
  })

  test('a label tied to it by for, or around it, names it and toggles it', async function () {
    await render(
      <template>
        <Checkbox @name="terms" id="terms" />
        <label for="terms" data-test-terms-label>Accept terms and conditions</label>
        <label>
          <Checkbox @name="news" />
          Send me the newsletter
        </label>
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await terms.read('label').should.equal('Accept terms and conditions')
    await fixture('terms-label').locate().click()
    // a click on the label clicks the checkbox
    await terms.read('isChecked').should.be.true()

    const news = new CheckboxHarness('news')
    await news.read('label').should.equal('Send me the newsletter')
    await news.locate(news.element.parentElement).click()
    await news.read('isChecked').should.be.true()
    await a11yAudit()
  })

  test('in a form: a hidden checkbox submits it, repeats name, value and form, and a reset restores it', async function () {
    class State {
      @tracked name = 'terms'
    }
    const state = new State()
    let changes = 0
    const counted = () => changes++
    await render(
      <template>
        <form id="signup" data-test-signup {{on "change" counted}}>
          <Checkbox @name="terms" name={{state.name}} @required={{true}} aria-label="Terms" />
          <Checkbox
            @name="news"
            name="news"
            value="yes"
            @defaultChecked={{true}}
            aria-label="News"
          />
        </form>
        <Checkbox @name="outside" name="outside" form="signup" aria-label="Outside" />
      </template>,
    )

    const formElement = fixture('signup').element as HTMLFormElement
    const terms = new CheckboxHarness('terms')
    const news = new CheckboxHarness('news')
    const outside = new CheckboxHarness('outside')

    await terms.read('isRequired').should.be.true()
    await terms.attributeOf('input', 'type').should.equal('checkbox')
    await terms.attributeOf('input', 'name').should.equal('terms')
    await terms.attributeOf('input', 'aria-hidden').should.equal('true')
    await terms.attributeOf('input', 'tabindex').should.equal('-1')
    await the(terms.input!.required).should.be.true()
    // a required checkbox blocks the form until checked
    await the(formElement.checkValidity()).should.be.false()
    // unseen
    await terms.styleOf('input', 'opacity').should.equal('0')
    await terms.styleOf('input', 'pointer-events').should.equal('none')
    await news.attributeOf('input', 'value').should.equal('yes')
    // form="…" reaches outside it
    await outside.attributeOf('input', 'form').should.equal('signup')

    await terms.click()
    await outside.click()
    await the(formElement.checkValidity()).should.be.true()
    await the([...new FormData(formElement).entries()]).should.eql([
      ['terms', 'on'],
      ['news', 'yes'],
      ['outside', 'on'],
    ])
    // the form heard a change from the checkbox inside it
    await the(changes).should.equal(1)

    state.name = 'accept'
    await settled()
    // it follows the name
    await terms.attributeOf('input', 'name').should.equal('accept')

    formElement.reset()
    await settled()
    // a reset puts it back to its first state
    await terms.read('isChecked').should.be.false()
    await news.read('isChecked').should.be.true()
    await the([...new FormData(formElement).entries()]).should.eql([['news', 'yes']])
    await a11yAudit()
  })

  test('@as renders another tag', async function () {
    await render(
      <template>
        <Checkbox @as="span" @name="terms" tabindex="0" aria-label="Accept terms" />
      </template>,
    )
    const terms = new CheckboxHarness('terms')
    await terms.tagNameOf('element').should.equal('span')
    await terms.attributeOf('element', 'role').should.equal('checkbox')
    await terms.click()
    await terms.read('isChecked').should.be.true()
    await a11yAudit()
  })
})
