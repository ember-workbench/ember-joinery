import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { the } from '@ember-joinery/test-support'
import { on } from '@ember/modifier'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ControllableState,
  controllable,
  type ControllableArgs,
} from '@ember-joinery/primitives/controllable-state'

interface DisclosureSignature {
  Args: ControllableArgs<'open', boolean>
  Blocks: { default: [] }
}

/** A disclosure written the way Joinery's components are: open is controllable. */
class Disclosure extends Component<DisclosureSignature> {
  open = controllable(this, 'open', false)

  toggle = () => this.open.set(open => !open)

  <template>
    <button
      type="button"
      data-test-toggle
      aria-expanded={{if this.open.value "true" "false"}}
      {{on "click" this.toggle}}
    >
      Details
    </button>
    {{#if this.open.value}}
      <p data-test-content>{{yield}}</p>
    {{/if}}
  </template>
}

interface PickerSignature {
  Args: ControllableArgs<'value', string>
}

/** The @value / @defaultValue / @onValueChange pattern. */
class Picker extends Component<PickerSignature> {
  value = controllable(this, 'value', 'apple')

  pick = (event: Event) => this.value.set((event.target as HTMLButtonElement).value)

  <template>
    <output data-test-output>{{this.value.value}}</output>
    <button type="button" value="apple" data-test-apple {{on "click" this.pick}}>Apple</button>
    <button type="button" value="pear" data-test-pear {{on "click" this.pick}}>Pear</button>
  </template>
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** The `aria-expanded` of the disclosure's button. */
const expanded = () => fixture('toggle').attributeOf('element', 'aria-expanded')

/** Clicks the disclosure's button. */
const toggle = () => fixture('toggle').locate().click()

module('Integration | primitives | controllable-state', function (hooks) {
  setupRenderingTest(hooks)

  test('uncontrolled, it owns the state, starting from the default', async function () {
    const changes: boolean[] = []
    const record = (open: boolean) => changes.push(open)

    await render(
      <template>
        <Disclosure @defaultOpen={{true}} @onOpenChange={{record}}>Shown</Disclosure>
      </template>,
    )
    // @defaultOpen seeds it
    await expanded().should.equal('true')
    await fixture('content').textOf().should.equal('Shown')

    await toggle()
    // a change takes effect without the caller
    await expanded().should.equal('false')
    await fixture('content').read('exists').should.be.false()

    await toggle()
    await expanded().should.equal('true')
    // @onOpenChange hears every change
    await the(changes).should.eql([false, true])
    await a11yAudit()
  })

  test('with no value and no default, it starts from the fallback', async function () {
    await render(
      <template>
        <Disclosure>Shown</Disclosure>
      </template>,
    )
    await expanded().should.equal('false')
    await toggle()
    // and works without @onOpenChange
    await expanded().should.equal('true')
    await a11yAudit()
  })

  test('controlled, it follows @open, and the caller decides', async function () {
    class State {
      @tracked open = false
      accept = true
      changes: boolean[] = []
      change = (open: boolean) => {
        this.changes.push(open)
        if (this.accept) this.open = open
      }
    }
    const state = new State()

    await render(
      <template>
        <Disclosure @open={{state.open}} @onOpenChange={{state.change}}>Shown</Disclosure>
      </template>,
    )
    await expanded().should.equal('false')

    await toggle()
    // the caller took the change
    await expanded().should.equal('true')

    state.accept = false
    await toggle()
    // the caller refused it, so nothing changed
    await expanded().should.equal('true')
    // each request reached the caller
    await the(state.changes).should.eql([true, false])

    state.open = false
    await settled()
    // a change from the caller shows
    await expanded().should.equal('false')
    await a11yAudit()
  })

  test('a controlled @open ignores @defaultOpen', async function () {
    await render(
      <template>
        <Disclosure @open={{false}} @defaultOpen={{true}}>Shown</Disclosure>
      </template>,
    )
    await expanded().should.equal('false')
    await a11yAudit()
  })

  test('the @value pattern, and no call when the value stays the same', async function () {
    const changes: string[] = []
    const record = (value: string) => changes.push(value)

    await render(<template><Picker @defaultValue="pear" @onValueChange={{record}} /></template>)
    await fixture('output').textOf().should.equal('pear')

    await fixture('pear').locate().click()
    // picking the current value changes nothing
    await the(changes).should.eql([])

    await fixture('apple').locate().click()
    await fixture('output').textOf().should.equal('apple')
    await the(changes).should.eql(['apple'])
    await a11yAudit()
  })

  test('the name must be one of the component’s arguments', async function () {
    class Misspelt extends Component<DisclosureSignature> {
      // @ts-expect-error: 'opn' isn't one of its arguments, so it doesn't compile
      open = controllable(this, 'opn', false)
    }
    // the type checker caught it
    await the(typeof Misspelt).should.equal('function')
    await a11yAudit()
  })

  test('ControllableState reads its inputs live, outside a component too', async function () {
    class Caller {
      @tracked value: number | undefined = undefined
      calls: number[] = []
    }
    const caller = new Caller()
    const state = new ControllableState<number>({
      value: () => caller.value,
      defaultValue: () => 5,
      onChange: () => value => caller.calls.push(value),
      fallback: 0,
    })

    await the(state.isControlled).should.be.false()
    // the default seeds it
    await the(state.value).should.equal(5)
    state.set(n => n + 1)
    // an updater gets the current value
    await the(state.value).should.equal(6)

    caller.value = 10
    // a value makes it controlled
    await the(state.isControlled).should.be.true()
    await the(state.value).should.equal(10)
    state.set(11)
    // controlled, set() only reports
    await the(state.value).should.equal(10)
    await the(caller.calls).should.eql([6, 11])
    await a11yAudit()
  })
})
