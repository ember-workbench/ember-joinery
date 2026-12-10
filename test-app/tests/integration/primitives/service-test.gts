import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { destroy, registerDestructor } from '@ember/destroyable'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import type Owner from '@ember/owner'
import type RouterService from '@ember/routing/router-service'
import Service from '@ember/service'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { asyncService, service } from '@ember-joinery/primitives/service'
import { the } from '@ember-joinery/test-support'
import { ReadoutHarness } from 'test-app/tests/fixtures/primitives/readout'
import { IncrementHarness } from 'test-app/tests/helpers/harnesses/primitives/service'

/** State a whole app shares, like a toaster's queue. */
class Counter {
  static made = 0
  static destroyed = 0

  @tracked count = 0
  owner: Owner

  constructor(owner: Owner) {
    Counter.made += 1
    this.owner = owner
    registerDestructor(this, () => (Counter.destroyed += 1))
  }

  increment = () => (this.count += 1)
}

class Increment extends Component {
  get counter() {
    return service(this, Counter)
  }

  <template>
    <button type="button" data-test-jn="increment" {{on "click" this.counter.increment}}>
      Add one
    </button>
  </template>
}

/** A service registered by name, typed through the registry as an app's own would be. */
class Greeter extends Service {
  greeting = 'hello from a registered service'
}

declare module '@ember/service' {
  interface Registry {
    'test-greeter': Greeter
  }
}

module('Integration | primitives | service', function (hooks) {
  setupRenderingTest(hooks)

  hooks.beforeEach(function () {
    Counter.made = 0
    Counter.destroyed = 0
  })

  test('components and templates share one instance per owner', async function () {
    await render(
      <template>
        <Increment />
        <Increment />
        {{#let (service Counter) as |counter|}}
          <output data-test-jn="readout">{{counter.count}}</output>
        {{/let}}
      </template>,
    )
    const count = new ReadoutHarness()
    const [first, second] = IncrementHarness.findAll()
    await count.read('text').should.equal('0')

    await first!.add()
    await second!.add()
    // both buttons and the template use the same counter
    await count.read('text').should.equal('2')
    // made once
    await the(Counter.made).should.equal(1)

    const shared = service(this.owner, Counter)
    // the owner itself works as the context
    await the(shared.count).should.equal(2)
    // the class is constructed with the owner
    await the(shared.owner).should.equal(this.owner)
    await a11yAudit()
  })

  test('each test gets its own instance', async function () {
    // nothing carried over
    await the(service(this.owner, Counter).count).should.equal(0)
    await the(Counter.made).should.equal(1)
    await a11yAudit()
  })

  test('the instance is destroyed with its owner', async function () {
    // Any object with lookup() counts as an owner; destroying the test's own owner early would
    // upset ember-qunit's teardown.
    const owner = { lookup: () => undefined } as unknown as Owner
    const counter = service(owner, Counter)
    await the(counter.owner).should.equal(owner)
    destroy(owner)
    await settled()
    // its destructor ran
    await the(Counter.destroyed).should.equal(1)
    await a11yAudit()
  })

  test('a function makes the instance itself, once per owner', async function () {
    let calls = 0
    const make = () => {
      calls += 1
      return { label: 'made by hand' }
    }
    const first = service(this.owner, make)
    await the(service(this.owner, make)).should.equal(first)
    await the(first.label).should.equal('made by hand')
    await the(calls).should.equal(1)
    await a11yAudit()
  })

  test('in JavaScript it needs a context', async function (assert) {
    assert.throws(
      () => (service as (definition: typeof Counter) => Counter)(Counter),
      /service\(this, Toasts\)/,
    )
    await a11yAudit()
  })

  test('a name looks up a registered service, in templates and JavaScript', async function (assert) {
    this.owner.register('service:test-greeter', Greeter)
    await render(
      <template>
        {{#let (service "test-greeter") as |greeter|}}
          <output data-test-jn="readout" data-test-jn-name="greeting">{{greeter.greeting}}</output>
        {{/let}}
        {{#let (service "router") as |router|}}
          <p data-test-jn="readout" data-test-jn-name="router">
            {{if router.rootURL "the router service"}}
          </p>
        {{/let}}
      </template>,
    )
    await new ReadoutHarness('greeting')
      .read('text')
      .should.equal('hello from a registered service')
    await new ReadoutHarness('router').read('text').should.equal('the router service')

    const router: RouterService = service(this.owner, 'router')
    // the one @service injects
    await the(router).should.equal(this.owner.lookup('service:router'))
    assert.throws(() => service(this.owner, 'nothing-here'), /no service registered/)
    await a11yAudit()
  })

  module('asyncService', function () {
    test('loads the class once, then shares one instance per owner', async function () {
      let loads = 0
      const loader = async () => {
        loads += 1
        await Promise.resolve()
        return { default: Counter }
      }

      class Cart extends Component {
        get counter() {
          return asyncService(this, loader)
        }

        <template>
          {{#if this.counter.isLoading}}
            <p>Loading…</p>
          {{else if this.counter.resolved}}
            <button
              type="button"
              data-test-jn="increment"
              {{on "click" this.counter.resolved.increment}}
            >
              Add one ({{this.counter.resolved.count}})
            </button>
          {{/if}}
        </template>
      }

      await render(
        <template>
          <Cart />
          <Cart />
        </template>,
      )
      const buttons = IncrementHarness.findAll()
      // both loaded
      await the(buttons).should.have.length(2)
      // the loader ran once
      await the(loads).should.equal(1)

      await buttons[0]!.add()
      // both read the one instance
      await the(buttons.map(button => button.label)).should.eql(['Add one (1)', 'Add one (1)'])
      const state = asyncService(this.owner, loader)
      // the same as service()
      await the(state.resolved).should.equal(service(this.owner, Counter))
      await a11yAudit()
    })

    test('shows the loading state while the class loads', async function () {
      let finish: (value: typeof Counter) => void = () => {}
      const loader = () => new Promise<typeof Counter>(resolve => (finish = resolve))
      const state = asyncService(this.owner, loader)
      await the(state.isLoading).should.be.true()
      await the(state.resolved).should.be.undefined()
      finish(Counter)
      await settled()
      await the(state.isLoading).should.be.false()
      await the(state.resolved instanceof Counter).should.be.true()
      await a11yAudit()
    })

    test('a failed load is an error, with the reason', async function () {
      const failure = new Error('offline')
      const loader = () => Promise.reject(failure)
      const state = asyncService(this.owner, loader)
      await settled()
      await the(state.isLoading).should.be.false()
      await the(state.error?.original).should.equal(failure)
      await the(state.error?.reason).should.equal('Promise rejected while waiting to resolve')
      await the(state.resolved).should.be.undefined()
      await a11yAudit()
    })

    test('each owner gets its own instance', async function () {
      const loader = () => Promise.resolve(Counter)
      const other = { lookup: () => undefined } as unknown as Owner
      const mine = asyncService(this.owner, loader)
      const theirs = asyncService(other, loader)
      await settled()
      await the(mine.resolved).should.not.equal(theirs.resolved)
      await the(theirs.resolved?.owner).should.equal(other)
      destroy(other)
      await a11yAudit()
    })
  })
})
