import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { registerDestructor } from '@ember/destroyable'
import { tracked } from '@glimmer/tracking'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Consume, Provide } from '@ember-joinery/primitives/dom-context'
import { Harness, the } from '@ember-joinery/test-support'
import { ReadoutHarness } from 'test-app/tests/fixtures/primitives/readout'

class Counter {
  static destroyed = 0
  @tracked count = 0
  increment = () => (this.count += 1)
  constructor() {
    registerDestructor(this, () => (Counter.destroyed += 1))
  }
}

class Greeting {
  greeting = 'hello'
  name = 'world'
}

class Visibility {
  @tracked shown = true
}

/** A string key leaves the data untyped, so this reads it as a Counter. */
const countOf = (data: unknown) => (data as Counter).count

const ConsumeCount: TOC<{ Args: { name: string } }> = <template>
  <Consume @key="store" as |context|>
    <output data-test-jn="readout" data-test-jn-name={{@name}}>{{countOf context.data}}</output>
  </Consume>
</template>

/** The counter's button: adds one. */
class AddHarness extends Harness {
  static override component = 'add'
}

/** The text of the readout named `name`. */
const read = (name?: string) => new ReadoutHarness(name).text

module('Integration | primitives | dom-context', function (hooks) {
  setupRenderingTest(hooks)

  hooks.beforeEach(() => {
    Counter.destroyed = 0
  })

  test('a consumer reads the nearest provider of its key', async function () {
    await render(
      <template>
        <Provide @data={{Greeting}}>
          <Consume @key={{Greeting}} as |context|>
            <p data-test-jn="readout">{{context.data.greeting}},
              {{context.data.name}}!</p>
          </Consume>
        </Provide>
      </template>,
    )
    const greeting = new ReadoutHarness()
    await greeting.read('text').should.equal('hello, world!')
    const provider = greeting.element.parentElement!
    // inside the provider's element
    await the(provider.tagName).should.equal('DIV')
    // which adds nothing to the layout
    await the(provider.style.display).should.equal('contents')
    await a11yAudit()
  })

  test('the data is reactive, and every consumer shares one instance', async function () {
    await render(
      <template>
        <Provide @data={{Counter}}>
          <Consume @key={{Counter}} as |context|>
            <button type="button" data-test-jn="add" {{on "click" context.data.increment}}>
              Add one
            </button>
            <output data-test-jn="readout" data-test-jn-name="a">{{context.data.count}}</output>
          </Consume>
          <section>
            <Consume @key={{Counter}} as |context|>
              <output data-test-jn="readout" data-test-jn-name="b">{{context.data.count}}</output>
            </Consume>
          </section>
        </Provide>
      </template>,
    )
    const add = new AddHarness()
    await add.locate().click()
    await add.locate().click()
    await the(read('a')).should.equal('2')
    // a deeper consumer sees the same instance
    await the(read('b')).should.equal('2')
    await a11yAudit()
  })

  test('two providers with the same key are independent; the nearest wins', async function () {
    const outer = Object.assign(new Counter(), { count: 1 })
    const inner = Object.assign(new Counter(), { count: 5 })
    await render(
      <template>
        <Provide @data={{outer}} @key="store">
          <ConsumeCount @name="outer" />
          <Provide @data={{inner}} @key="store">
            <ConsumeCount @name="inner" />
          </Provide>
        </Provide>
      </template>,
    )
    await the(read('outer')).should.equal('1')
    // the nearest provider
    await the(read('inner')).should.equal('5')
    await a11yAudit()
  })

  test('a function is called once per provider; its instance goes with the provider', async function () {
    let made = 0
    const makeCounter = () => {
      made += 1
      return new Counter()
    }
    const visibility = new Visibility()
    await render(
      <template>
        {{#if visibility.shown}}
          <Provide @data={{makeCounter}}>
            <Consume @key={{makeCounter}} as |context|>
              <output>{{context.data.count}}</output>
            </Consume>
            <Consume @key={{makeCounter}} as |context|>{{context.data.count}}</Consume>
          </Provide>
        {{/if}}
      </template>,
    )
    await the(made).should.equal(1)
    visibility.shown = false
    await settled()
    // destroyed with its provider
    await the(Counter.destroyed).should.equal(1)
    await a11yAudit()
  })

  test('@element: another tag, or none', async function () {
    await render(
      <template>
        <Provide @data={{Greeting}} @element="section">
          <Consume @key={{Greeting}} as |context|>
            <p data-test-jn="readout" data-test-jn-name="tag">{{context.data.name}}</p>
          </Consume>
        </Provide>
        <Provide @data={{Counter}} @element={{false}}>
          <Consume @key={{Counter}} as |context|>
            <p data-test-jn="readout" data-test-jn-name="none">{{context.data.count}}</p>
          </Consume>
        </Provide>
      </template>,
    )
    const tagged = new ReadoutHarness('tag')
    const none = new ReadoutHarness('none')
    await tagged.read('text').should.equal('world')
    // another tag
    await the(tagged.element.parentElement!.tagName).should.equal('SECTION')
    await none.read('text').should.equal('0')
    // none: no element of its own
    await the(none.element.parentElement).should.equal(tagged.element.parentElement!.parentElement)
    await a11yAudit()
  })

  test('reading the data with no provider above throws', async function (assert) {
    let context: { readonly data: Greeting } | undefined
    const keep = (value: { readonly data: Greeting }) => {
      context = value
    }
    await render(
      <template>
        <Consume @key={{Greeting}} as |c|>{{keep c}}</Consume>
      </template>,
    )
    assert.throws(() => context!.data, /found no <Provide> above it/)
    await a11yAudit()
  })
})
