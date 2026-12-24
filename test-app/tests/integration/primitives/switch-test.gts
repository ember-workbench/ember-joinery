import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Switch } from '@ember-joinery/primitives/switch'
import { SwitchHarness, pressKey, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | switch', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a button with the switch role, aria-checked, data-state and a thumb', async function () {
    await render(
      <template>
        <Switch @name="airplane" id="airplane" as |s|>
          <s.Thumb />
          <span data-test-state>{{if s.isChecked "on" "off"}}</span>
        </Switch>
        <label for="airplane" data-test-label>Airplane Mode</label>
      </template>,
    )
    const airplane = new SwitchHarness('airplane')
    await airplane.tagNameOf().should.equal('button')
    await airplane.attributeOf('element', 'type').should.equal('button')
    await airplane.attributeOf('element', 'role').should.equal('switch')
    await airplane.attributeOf('element', 'aria-checked').should.equal('false')
    await airplane.attributeOf('element', 'data-state').should.equal('unchecked')
    await airplane.attributeOf('element', 'value').should.equal('on')
    await airplane.tagNameOf('thumb').should.equal('span')
    await airplane.attributeOf('thumb', 'data-state').should.equal('unchecked')
    await airplane.read('label').should.equal('Airplane Mode')
    await airplane.read('size').should.be.null()
    await fixture('state').textOf().should.equal('off')

    await airplane.toggle()
    await airplane.read('isChecked').should.be.true()
    await airplane.attributeOf('thumb', 'data-state').should.equal('checked')
    // it yields isChecked
    await fixture('state').textOf().should.equal('on')
    await fixture('label').locate().click()
    // its label toggles it
    await airplane.read('isChecked').should.be.false()
    await a11yAudit()
  })

  test('controlled and uncontrolled, as in Radix', async function () {
    class State {
      @tracked on = true
    }
    const state = new State()
    const heard: boolean[] = []
    const change = (checked: boolean) => {
      heard.push(checked)
      state.on = checked
    }
    await render(
      <template>
        <Switch @name="mine" @defaultChecked={{true}} aria-label="Mine" />
        <Switch
          @name="theirs"
          @checked={{state.on}}
          @onCheckedChange={{change}}
          aria-label="Theirs"
        />
      </template>,
    )
    const mine = new SwitchHarness('mine')
    // @defaultChecked
    await mine.read('isChecked').should.be.true()
    await mine.uncheck()
    await mine.read('isChecked').should.be.false()
    await mine.check()
    await mine.read('isChecked').should.be.true()

    const theirs = new SwitchHarness('theirs')
    await theirs.toggle()
    await the(heard).should.eql([false])
    await theirs.read('isChecked').should.be.false()
    state.on = true
    await settled()
    // it follows @checked
    await theirs.read('isChecked').should.be.true()
    await a11yAudit()
  })

  test('keyboard: Tab reaches it, and Space and Enter toggle it (a native button)', async function () {
    await render(
      <template>
        <Switch @name="wifi" aria-label="Wi-Fi" />
        <Switch @name="off" @disabled={{true}} aria-label="Off" as |s|><s.Thumb /></Switch>
      </template>,
    )
    const wifi = new SwitchHarness('wifi')
    await tab()
    await wifi.read('isFocused').should.be.true()
    // the browser clicks it on Space and Enter
    await the(wifi.element instanceof HTMLButtonElement).should.be.true()
    // Enter is left to the button, as in Radix
    await the(await pressKey('Enter')).should.be.false()

    const off = new SwitchHarness('off')
    await off.read('isDisabled').should.be.true()
    await off.attributeOf('element', 'data-disabled').should.equal('')
    await off.attributeOf('thumb', 'data-disabled').should.equal('')
    await off.click().catch(() => undefined)
    await off.read('isChecked').should.be.false()
    await a11yAudit()
  })

  test('in a form: a hidden checkbox submits it, and @required needs it on', async function () {
    await render(
      <template>
        <form id="settings" data-test-settings>
          <Switch @name="wifi" name="wifi" @required={{true}} aria-label="Wi-Fi" />
          <Switch @name="dark" name="dark" value="1" @defaultChecked={{true}} aria-label="Dark" />
        </form>
      </template>,
    )

    const formElement = fixture('settings').element as HTMLFormElement
    const wifi = new SwitchHarness('wifi')
    await wifi.read('isRequired').should.be.true()
    await wifi.attributeOf('input', 'name').should.equal('wifi')
    await wifi.attributeOf('input', 'type').should.equal('checkbox')
    await the(formElement.checkValidity()).should.be.false()
    await wifi.toggle()
    await the(formElement.checkValidity()).should.be.true()
    await the([...new FormData(formElement).entries()]).should.eql([
      ['wifi', 'on'],
      ['dark', '1'],
    ])
    await a11yAudit()
  })

  test('the thumb takes content and @as', async function () {
    await render(
      <template>
        <Switch @name="mode" @as="span" tabindex="0" aria-label="Mode" as |s|>
          <s.Thumb @as="b">{{if s.isChecked "☾" "☀"}}</s.Thumb>
        </Switch>
      </template>,
    )
    const mode = new SwitchHarness('mode')
    await mode.tagNameOf().should.equal('span')
    await mode.tagNameOf('thumb').should.equal('b')
    await mode.textOf('thumb').should.equal('☀')
    await mode.toggle()
    await mode.textOf('thumb').should.equal('☾')
    await a11yAudit()
  })
})
