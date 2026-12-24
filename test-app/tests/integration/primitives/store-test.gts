import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { destroy, isDestroyed, registerDestructor } from '@ember/destroyable'
import { getOwner, setOwner } from '@ember/owner'
import { service as injected } from '@ember/service'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import type Owner from '@ember/owner'
import type RouterService from '@ember/routing/router-service'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { createStore, findOwner, isOwner } from '@ember-joinery/primitives/store'
import { service } from '@ember-joinery/primitives/service'
import { the } from '@ember-joinery/test-support'
import { CounterHarness } from 'test-app/tests/helpers/harnesses/primitives/store'

/** A counter's own state: one per Counter component. */
class Tally {
  static made = 0
  static destroyed = 0

  @tracked count = 0
  @injected declare router: RouterService
  owner: Owner

  constructor(owner: Owner) {
    Tally.made += 1
    this.owner = owner
    registerDestructor(this, () => (Tally.destroyed += 1))
  }

  add = () => (this.count += 1)
}

class Counter extends Component<{ Args: { name: string } }> {
  get tally() {
    return createStore(this, Tally)
  }

  <template>
    <div data-test-jn="counter" data-test-jn-name={{@name}}>
      <button type="button" data-test-jn-part="add" {{on "click" this.tally.add}}>Add one</button>
      <output data-test-jn-part="count">{{this.tally.count}}</output>
    </div>
  </template>
}

class Visibility {
  @tracked shown = true
}

module('Integration | primitives | store', function (hooks) {
  setupRenderingTest(hooks)

  hooks.beforeEach(function () {
    Tally.made = 0
    Tally.destroyed = 0
  })

  test('each context gets its own instance, and keeps it', async function () {
    await render(
      <template>
        <Counter @name="first" />
        <Counter @name="second" />
      </template>,
    )
    const first = new CounterHarness('first')
    const second = new CounterHarness('second')

    await first.add()
    await first.add()
    await second.add()
    // the first counter has its own tally
    await first.read('count').should.equal(2)
    // and so does the second
    await second.read('count').should.equal(1)
    // one per component, however often it is read
    await the(Tally.made).should.equal(2)
    await a11yAudit()
  })

  test('the instance is destroyed with its context', async function () {
    const visibility = new Visibility()
    await render(
      <template>
        {{#if visibility.shown}}
          <Counter @name="only" />
        {{/if}}
      </template>,
    )
    await the(Tally.destroyed).should.equal(0)
    visibility.shown = false
    await settled()
    // its destructor ran when the component went
    await the(Tally.destroyed).should.equal(1)
    await a11yAudit()
  })

  test('the class is constructed with the owner, so services are injected', async function () {
    const context = {}
    const owner = this.owner
    setOwner(context, owner) // any object can be a context once it has an owner

    const tally = createStore(context, Tally)
    await the(tally.owner).should.equal(owner)
    // the instance has the owner too
    await the(getOwner(tally)).should.equal(owner)
    // @service works in it
    await the<unknown>(tally.router).should.equal(owner.lookup('service:router'))
    // the same instance, every time
    await the(createStore(context, Tally)).should.equal(tally)
    await a11yAudit()
  })

  test('the owner itself is a context: what service() uses', async function () {
    const fromStore = createStore(this.owner, Tally)
    // one instance per owner
    await the(service(this.owner, Tally)).should.equal(fromStore)
    await a11yAudit()
  })

  test('a function makes the instance itself, once per context', async function () {
    let calls = 0
    const make = () => {
      calls += 1
      return { label: `draft ${calls}` }
    }
    const a = { owner: this.owner }
    const b = { owner: this.owner }
    await the(createStore(a, make).label).should.equal('draft 1')
    // kept
    await the(createStore(a, make).label).should.equal('draft 1')
    // another context, another one
    await the(createStore(b, make).label).should.equal('draft 2')
    await the(calls).should.equal(2)
    await a11yAudit()
  })

  test('destroying a plain context destroys what it holds', async function () {
    const context = { owner: this.owner }
    createStore(context, Tally)
    destroy(context)
    await settled()
    await the(Tally.destroyed).should.equal(1)
    await a11yAudit()
  })

  test('any object is a context, with an owner or without: made when first asked for', async function (assert) {
    class Demo {
      two = 2
      made: unknown[]
      constructor(...args: unknown[]) {
        this.made = args
        assert.step('created')
      }
    }
    // A class of your own, with no owner: as ember-primitives' own test has it.
    class Host {
      get foo() {
        return createStore(this, Demo)
      }
    }

    const host = new Host()
    assert.verifySteps([], 'nothing is made until it is asked for')
    await the(host.foo.two).should.equal(2)
    // the same instance each time
    await the(host.foo).should.equal(host.foo)
    assert.verifySteps(['created'])
    // constructed with nothing, as there is no owner
    await the(host.foo.made).should.eql([])
    // and given none
    await the(getOwner(host.foo)).should.be.undefined()

    const demo = host.foo
    destroy(host)
    await settled()
    // destroyed with its context
    await the(isDestroyed(demo)).should.be.true()
    await a11yAudit()
  })

  test('a context must be an object', async function (assert) {
    assert.throws(
      () => createStore('text' as unknown as object, Tally),
      /createStore\(\) needs an object/,
    )
    await a11yAudit()
  })

  test('findOwner and isOwner', async function () {
    const owner = this.owner
    await the(isOwner(owner)).should.be.true()
    // lookup() is all an owner needs
    await the(isOwner({ lookup() {} })).should.be.true()
    await the(isOwner({})).should.be.false()
    await the(isOwner(null)).should.be.false()
    // an owner is its own
    await the(findOwner(owner)).should.equal(owner)
    // the test context's owner
    await the(findOwner(this)).should.equal(owner)
    // an owner property
    await the(findOwner({ owner })).should.equal(owner)
    await the(findOwner({})).should.be.undefined()
    await the(findOwner('text')).should.be.undefined()
    await a11yAudit()
  })
})
