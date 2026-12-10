import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { nativeValue } from '@ember-joinery/primitives/native-value'
import {
  InputHarness,
  NativeSelectHarness,
  TextareaHarness,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  ComposingInputHarness,
  FormHarness,
} from 'test-app/tests/helpers/harnesses/primitives/native-value'

/** The values a callback heard, in order. */
function recorder(): { values: string[]; record: (value: string) => void } {
  const values: string[] = []
  return { values, record: (value: string) => void values.push(value) }
}

class State {
  @tracked value: string | undefined
  constructor(value?: string) {
    this.value = value
  }
}

module('Integration | primitives | native-value', function (hooks) {
  setupRenderingTest(hooks)

  test('uncontrolled, it starts from defaultValue, keeps what is typed, and reports it', async function () {
    const heard = recorder()
    await render(
      <template>
        <input
          aria-label="Name"
          data-test-jn="input"
          {{nativeValue defaultValue="Ada" onValueChange=heard.record}}
        />
        <textarea
          aria-label="Bio"
          data-test-jn="textarea"
          {{nativeValue defaultValue="Hello"}}
        ></textarea>
      </template>,
    )
    const field = new InputHarness()
    // it shows the default
    await field.read('value').should.equal('Ada')
    // a textarea too
    await new TextareaHarness().read('value').should.equal('Hello')

    await field.fillIn('Grace')
    // it keeps its own value
    await field.read('value').should.equal('Grace')
    await field.typeIn('!')
    await field.read('value').should.equal('Grace!')
    // every change is reported once
    await the(heard.values).should.eql(['Grace', 'Grace!'])
    await a11yAudit()
  })

  test('uncontrolled with no default, it starts from what the control shows', async function () {
    const heard = recorder()
    await render(
      <template>
        <input aria-label="City" data-test-jn="input" value="Paris" {{nativeValue}} />
        <div data-test-jn="native-select">
          <select
            aria-label="Fruit"
            data-test-jn-part="select"
            {{nativeValue onValueChange=heard.record}}
          >
            <option value="apple">Apple</option>
            <option value="pear" selected>Pear</option>
          </select>
        </div>
      </template>,
    )
    // its value attribute
    await new InputHarness().read('value').should.equal('Paris')
    const picker = new NativeSelectHarness()
    // a select keeps its selected option
    await picker.read('value').should.equal('pear')
    await picker.select('apple')
    await picker.read('value').should.equal('apple')
    await the(heard.values).should.eql(['apple'])
    await a11yAudit()
  })

  test('controlled, it shows the value, and the caller decides every change', async function () {
    const state = new State('ada')
    const heard = recorder()
    const lowerCase = (value: string) => {
      heard.record(value)
      state.value = value.toLowerCase()
    }
    await render(
      <template>
        <input
          aria-label="Username"
          data-test-jn="input"
          {{nativeValue value=state.value onValueChange=lowerCase}}
        />
      </template>,
    )
    const field = new InputHarness()
    await field.read('value').should.equal('ada')

    await field.fillIn('GRACE')
    // the change goes to the caller
    await the(heard.values).should.eql(['GRACE'])
    // and it shows what the caller made of it
    await field.read('value').should.equal('grace')

    state.value = 'lin'
    await settled()
    // a change from outside shows
    await field.read('value').should.equal('lin')
    // without being reported back
    await the(heard.values).should.eql(['GRACE'])
    await a11yAudit()
  })

  test('controlled, a change the caller refuses is undone', async function () {
    const state = new State('fixed')
    const heard = recorder()
    await render(
      <template>
        <input
          aria-label="Fixed"
          data-test-jn="input"
          {{nativeValue value=state.value onValueChange=heard.record}}
        />
        <div data-test-jn="native-select">
          <select
            aria-label="Plan"
            data-test-jn-part="select"
            {{nativeValue value="free" onValueChange=heard.record}}
          >
            <option value="free">Free</option>
            <option value="pro">Pro</option>
          </select>
        </div>
      </template>,
    )
    const field = new InputHarness()
    await field.fillIn('changed')
    // the caller heard it
    await the(heard.values).should.eql(['changed'])
    // and the input shows the value it was given
    await field.read('value').should.equal('fixed')

    const picker = new NativeSelectHarness()
    await picker.select('pro')
    await the(heard.values).should.eql(['changed', 'pro'])
    // a select too
    await picker.read('value').should.equal('free')
    await a11yAudit()
  })

  test('controlled, a change is left alone while an input method composes', async function () {
    const heard = recorder()
    await render(
      <template>
        <input
          aria-label="Word"
          data-test-jn="input"
          {{nativeValue value="" onValueChange=heard.record}}
        />
      </template>,
    )
    const field = new ComposingInputHarness()
    field.control.value = 'に'
    field.control.dispatchEvent(new InputEvent('input', { bubbles: true, isComposing: true }))
    await settled()
    await the(heard.values).should.eql(['に'])
    // not undone mid-composition
    await field.read('value').should.equal('に')
    await field.endComposition()
    // but once it is done
    await field.read('value').should.equal('')
    await a11yAudit()
  })

  test('a form reset goes back to the starting value, and says so', async function () {
    const uncontrolled = recorder()
    const controlled = recorder()
    const state = new State('start')
    const take = (value: string) => {
      controlled.record(value)
      state.value = value
    }
    await render(
      <template>
        <form aria-label="Profile">
          <input
            aria-label="Name"
            data-test-jn="input"
            data-test-jn-name="uncontrolled"
            {{nativeValue defaultValue="Ada" onValueChange=uncontrolled.record}}
          />
          <input
            aria-label="Nickname"
            data-test-jn="input"
            data-test-jn-name="controlled"
            {{nativeValue value=state.value onValueChange=take}}
          />
          <button type="reset" data-test-reset>Reset</button>
        </form>
      </template>,
    )
    const name = new InputHarness('uncontrolled')
    const nickname = new InputHarness('controlled')
    await name.fillIn('Grace')
    await nickname.fillIn('later')
    await the(state.value).should.equal('later')

    await new FixtureHarness('reset').locate().click()
    // uncontrolled, back to its default
    await name.read('value').should.equal('Ada')
    // and the change is reported
    await the(uncontrolled.values).should.eql(['Grace', 'Ada'])
    // controlled, the caller is asked
    await the(controlled.values).should.eql(['later', 'start'])
    // and took it
    await nickname.read('value').should.equal('start')
    await a11yAudit()
  })

  test("a form reset that's cancelled changes nothing", async function () {
    const heard = recorder()
    const cancel = (event: Event) => event.preventDefault()
    await render(
      <template>
        <form aria-label="Profile" data-test-form {{on "reset" cancel}}>
          <input
            aria-label="Name"
            data-test-jn="input"
            {{nativeValue defaultValue="Ada" onValueChange=heard.record}}
          />
        </form>
      </template>,
    )
    const name = new InputHarness()
    await name.fillIn('Grace')
    await new FormHarness().sendReset()
    await name.read('value').should.equal('Grace')
    await the(heard.values).should.eql(['Grace'])
    await a11yAudit()
  })

  test("a select shows its value once the value's option renders", async function () {
    class Options {
      @tracked list: { value: string; label: string }[] = []
    }
    const options = new Options()
    await render(
      <template>
        <div data-test-jn="native-select">
          <select aria-label="Country" data-test-jn-part="select" {{nativeValue value="ca"}}>
            {{#each options.list as |choice|}}
              <option value={{choice.value}}>{{choice.label}}</option>
            {{/each}}
          </select>
        </div>
      </template>,
    )
    const picker = new NativeSelectHarness()
    // no options yet
    await picker.read('value').should.equal('')

    options.list = [
      { value: 'us', label: 'United States' },
      { value: 'ca', label: 'Canada' },
    ]
    await settled()
    // it picks its value once it can
    await picker.read('value').should.equal('ca')
    await picker.read('selectedText').should.equal('Canada')
    await a11yAudit()
  })

  test('a select with no option for its value keeps the one it shows', async function () {
    await render(
      <template>
        <div data-test-jn="native-select">
          <select aria-label="Size" data-test-jn-part="select" {{nativeValue value="xl"}}>
            <option value="s">Small</option>
            <option value="m">Medium</option>
          </select>
        </div>
      </template>,
    )
    // not a blank select
    await new NativeSelectHarness().read('value').should.equal('s')
    await a11yAudit()
  })

  test('a file input is never given a value it cannot take', async function () {
    const state = new State('C:\\fakepath\\photo.png')
    await render(
      <template>
        <input
          aria-label="Photo"
          type="file"
          data-test-jn="input"
          {{nativeValue value=state.value}}
        />
      </template>,
    )
    const photo = new InputHarness()
    // browsers allow only clearing it; nothing threw
    await photo.read('value').should.equal('')
    state.value = ''
    await settled()
    await rerender()
    await photo.read('value').should.equal('')
    await a11yAudit()
  })
})
