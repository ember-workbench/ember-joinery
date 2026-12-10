import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { part } from '@ember-joinery/primitives/part'
import {
  Toggle,
  toggleSpec,
  toggleStateAttributes,
  type ToggleOptions,
} from '@ember-joinery/primitives/toggle'
import { ToggleHarness, the } from '@ember-joinery/test-support'

class State {
  @tracked pressed = false
  changes: boolean[] = []
  set = (pressed: boolean) => {
    this.changes.push(pressed)
    this.pressed = pressed
  }
}

module('Integration | primitives | toggle', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a button with aria-pressed and data-state, which a press flips', async function () {
    await render(
      <template>
        <Toggle @name="bold" as |pressed|>Bold {{if pressed "on" "off"}}</Toggle>
      </template>,
    )
    const bold = new ToggleHarness('bold')
    await bold.tagNameOf('element').should.equal('button')
    await bold.attributeOf('element', 'type').should.equal('button')
    await bold.attributeOf('element', 'aria-pressed').should.equal('false')
    await bold.attributeOf('element', 'data-state').should.equal('off')
    await bold.read('isPressed').should.be.false()
    await bold.read('text').should.equal('Bold off')

    await bold.toggle()
    await bold.read('isPressed').should.be.true()
    await bold.read('state').should.equal('on')
    // it yields the state
    await bold.read('text').should.equal('Bold on')
    await bold.toggle()
    await bold.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('uncontrolled: @defaultPressed starts it, and @onPressedChange hears each change', async function () {
    const changes: boolean[] = []
    const change = (pressed: boolean) => changes.push(pressed)
    await render(
      <template>
        <Toggle @defaultPressed={{true}} @onPressedChange={{change}}>Italic</Toggle>
      </template>,
    )
    const italic = new ToggleHarness()
    await italic.read('isPressed').should.be.true()
    await italic.toggle()
    await italic.toggle()
    await the(changes).should.eql([false, true])
    await italic.read('isPressed').should.be.true()
    await a11yAudit()
  })

  test('controlled: @pressed is the state, and @onPressedChange asks for a new one', async function () {
    const state = new State()
    const asked: boolean[] = []
    const ask = (pressed: boolean) => asked.push(pressed)
    await render(
      <template>
        <Toggle @pressed={{state.pressed}} @onPressedChange={{state.set}} @name="taken">A</Toggle>
        <Toggle @pressed={{false}} @onPressedChange={{ask}} @name="kept">B</Toggle>
      </template>,
    )
    const taken = new ToggleHarness('taken')
    await taken.toggle()
    await taken.read('isPressed').should.be.true()
    await the(state.changes).should.eql([true])
    state.pressed = false
    await settled()
    // it follows @pressed
    await taken.read('isPressed').should.be.false()

    const kept = new ToggleHarness('kept')
    await kept.toggle()
    // it asked
    await the(asked).should.eql([true])
    // but stays as the caller has it
    await kept.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('keyboard: a native button, so Enter and Space press it', async function () {
    await render(
      <template>
        <Toggle>Bold</Toggle>
      </template>,
    )
    const bold = new ToggleHarness()
    // in the tab order
    await the(bold.element.tabIndex).should.equal(0)
    // the browser presses it on Enter and Space
    await the(bold.element instanceof HTMLButtonElement).should.be.true()
    await bold.focus()
    await bold.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('disabled: data-disabled, and a press does nothing', async function () {
    const changes: boolean[] = []
    const change = (pressed: boolean) => changes.push(pressed)
    await render(
      <template>
        <Toggle @disabled={{true}} @onPressedChange={{change}}>Bold</Toggle>
      </template>,
    )
    const bold = new ToggleHarness()
    await bold.read('isDisabled').should.be.true()
    await bold.attributeOf('element', 'data-disabled').should.equal('')
    await bold.toggle().catch(() => undefined)
    await the(changes).should.eql([])
    await bold.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('a caller listener that prevents the default keeps it as it is', async function () {
    const stop = (event: Event) => event.preventDefault()
    await render(
      <template>
        <Toggle {{on "click" stop}}>Bold</Toggle>
      </template>,
    )
    const bold = new ToggleHarness()
    await bold.toggle()
    await bold.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('@as, and toggleSpec on an element of your own', async function () {
    const state = new State()
    const asToggle = part((options: ToggleOptions) => toggleSpec(options))
    await render(
      <template>
        <Toggle @as="span" role="button" tabindex="0" @name="span">Span</Toggle>
        <button
          type="button"
          data-test-jn="toggle"
          data-test-jn-name="own"
          {{asToggle pressed=state.pressed onPressedChange=state.set}}
        >Own</button>
      </template>,
    )
    await new ToggleHarness('span').tagNameOf('element').should.equal('span')
    const own = new ToggleHarness('own')
    await own.read('isPressed').should.be.false()
    await own.toggle()
    // the modifier asked, and the state came back
    await own.read('isPressed').should.be.true()
    await own.read('state').should.equal('on')
    await the(toggleStateAttributes({ pressed: true })).should.eql({
      'aria-pressed': 'true',
      'data-state': 'on',
      'data-disabled': undefined,
    })
    await a11yAudit()
  })
})
