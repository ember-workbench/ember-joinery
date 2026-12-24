import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import Component from '@glimmer/component'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { load } from '@ember-joinery/primitives/load'
import { ReadoutHarness } from 'test-app/tests/fixtures/primitives/readout'
import { RootHarness } from 'test-app/tests/helpers/fixture'

const Hi = <template>hi</template>

class Named extends Component<{ Args: { name: string } }> {
  get greeting() {
    return `hello ${this.args.name}`
  }

  <template>{{this.greeting}}</template>
}

function rootHTML(): string {
  return (getRootElement() as Element).innerHTML.trim()
}

module('Integration | primitives | load', function (hooks) {
  setupRenderingTest(hooks)

  // The four cases ember-primitives tests, as it does.
  test('a component: success at once, no loading state', async function (assert) {
    const Loader = load(Hi)
    const step = (message: string) => assert.step(message)
    await render(
      <template>
        <Loader>
          <:loading>{{step "loading"}}</:loading>
          <:error>{{step "error"}}</:error>
          <:success as |Loaded|>{{step "success"}}<Loaded /></:success>
        </Loader>
      </template>,
    )
    assert.verifySteps(['success'])
    // no elements of its own
    await the(rootHTML()).should.equal('hi')
    await a11yAudit()
  })

  test('a function returning a component', async function (assert) {
    const Loader = load(() => Hi)
    const step = (message: string) => assert.step(message)
    await render(
      <template>
        <Loader>
          <:loading>{{step "loading"}}</:loading>
          <:success as |Loaded|>{{step "success"}}<Loaded /></:success>
        </Loader>
      </template>,
    )
    assert.verifySteps(['success'])
    await the(rootHTML()).should.equal('hi')
    await a11yAudit()
  })

  test('a resolved promise shows the loading block first', async function (assert) {
    const Loader = load(() => Promise.resolve(Hi))
    const step = (message: string) => assert.step(message)
    await render(
      <template>
        <Loader>
          <:loading>{{step "loading"}}</:loading>
          <:success as |Loaded|>{{step "success"}}<Loaded /></:success>
        </Loader>
      </template>,
    )
    assert.verifySteps(['loading', 'success'])
    await the(rootHTML()).should.equal('hi')
    await a11yAudit()
  })

  test('an async function', async function () {
    const Loader = load(async () => {
      await Promise.resolve()
      return Hi
    })
    await render(
      <template>
        <Loader>
          <:loading>loading</:loading>
          <:success as |Loaded|><Loaded /></:success>
        </Loader>
      </template>,
    )
    await the(rootHTML()).should.equal('hi')
    await a11yAudit()
  })

  test('an import(): the module stands for its default export', async function () {
    const Greeting = load<{ Args: { name?: string } }>(
      () => import('test-app/tests/fixtures/primitives/lazy-greeting'),
    )
    await render(
      <template>
        <Greeting>
          <:loading>Loading…</:loading>
          <:success as |LazyGreeting|><LazyGreeting @name="Ada" /></:success>
        </Greeting>
      </template>,
    )
    await new ReadoutHarness('greeting').read('text').should.equal('Hello, Ada')
    await a11yAudit()
  })

  test('without a success block, the loaded component renders on its own', async function () {
    const Greeting = load(() => import('test-app/tests/fixtures/primitives/lazy-greeting'))
    await render(<template><Greeting /></template>)
    await new ReadoutHarness('greeting').read('text').should.equal('Hello, stranger')
    await a11yAudit()
  })

  test('a class component is the value, not a function to call', async function () {
    const Loader = load<{ Args: { name: string } }>(Named)
    await render(
      <template>
        <Loader>
          <:error as |error|>{{error.reason}}</:error>
          <:success as |Loaded|><Loaded @name="class" /></:success>
        </Loader>
      </template>,
    )
    await the(rootHTML()).should.equal('hello class')
    await a11yAudit()
  })

  test('a rejected promise yields the error', async function () {
    const failure = new Error('the chunk did not load')
    const Loader = load(() => Promise.reject(failure))
    let seen: unknown
    const capture = (original: unknown) => {
      seen = original
    }
    await render(
      <template>
        <Loader>
          <:error as |error|>
            <p role="alert" data-test-jn="readout" data-test-jn-name="error">{{error.reason}}</p>
            {{capture error.original}}
          </:error>
        </Loader>
      </template>,
    )
    const error = new ReadoutHarness('error')
    await error.read('text').should.equal('Promise rejected while waiting to resolve')
    await error.attributeOf('element', 'role').should.equal('alert')
    // with what it rejected with
    await the(seen).should.equal(failure)
    await a11yAudit()
  })

  test('a function that throws yields the error', async function () {
    const Loader = load(() => {
      throw new Error('broken')
    })
    await render(
      <template>
        <Loader>
          <:error as |error|>
            <p role="alert" data-test-jn="readout" data-test-jn-name="error">{{error.reason}}</p>
          </:error>
        </Loader>
      </template>,
    )
    await new ReadoutHarness('error')
      .read('text')
      .should.equal('Passed function threw an exception')
    await a11yAudit()
  })

  test('the function runs once, on the first render, and the result is kept', async function () {
    let calls = 0
    const Loader = load(() => {
      calls += 1
      return Promise.resolve(Hi)
    })
    // nothing loads until it renders
    await the(calls).should.equal(0)
    await render(
      <template>
        <Loader />
        <Loader />
      </template>,
    )
    await the(calls).should.equal(1)
    await new RootHarness().textOf().should.equal('hi hi')

    await render(
      <template>
        <Loader><:loading>loading</:loading></Loader>
      </template>,
    )
    // a later render shows it at once
    await the(rootHTML()).should.equal('hi')
    await the(calls).should.equal(1)
    await a11yAudit()
  })
})
