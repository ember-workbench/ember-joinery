import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { bodyClass } from '@ember-joinery/primitives/body-class'

/** The classes that <body> has now. */
const bodyClasses = () => the([...document.body.classList])

class State {
  @tracked shown = true
  @tracked classes: string | undefined = 'test-foo'
}

// Tests ported from ember-primitives' (originally ember-set-body-class's).
module('Integration | primitives | body-class', function (hooks) {
  setupRenderingTest(hooks)

  test('sets a class on <body>', async function () {
    await bodyClasses().should.not.include('test-foo')
    await render(<template>{{bodyClass "test-foo"}}</template>)
    await bodyClasses().should.include('test-foo')
    await a11yAudit()
  })

  test("the last test's class didn't bleed into this one", async function () {
    await bodyClasses().should.not.include('test-foo')
    await a11yAudit()
  })

  test('takes the class off when the helper stops rendering', async function () {
    const state = new State()
    await render(
      <template>
        {{#if state.shown}}
          {{bodyClass "test-foo"}}
        {{/if}}
      </template>,
    )
    await bodyClasses().should.include('test-foo')

    state.shown = false
    await settled()
    await bodyClasses().should.not.include('test-foo')

    state.shown = true
    await settled()
    await bodyClasses().should.include('test-foo')
    await a11yAudit()
  })

  test('the classes are reactive, and several at once work', async function () {
    const state = new State()
    await render(<template>{{bodyClass state.classes}}</template>)
    await bodyClasses().should.include('test-foo')

    state.classes = 'test-bar  test-baz'
    await settled()
    await bodyClasses().should.not.include('test-foo')
    await bodyClasses().should.include('test-bar')
    await bodyClasses().should.include('test-baz')

    state.classes = undefined
    await settled()
    await bodyClasses().should.not.include('test-bar')
    await bodyClasses().should.not.include('test-baz')
    await a11yAudit()
  })

  test('a class two helpers ask for stays until neither does', async function () {
    const state = new State()
    await render(
      <template>
        {{bodyClass "test-foo"}}
        {{#if state.shown}}
          {{bodyClass "test-foo"}}
        {{/if}}
      </template>,
    )
    await bodyClasses().should.include('test-foo')
    state.shown = false
    await settled()
    // the other helper still asks for it
    await bodyClasses().should.include('test-foo')
    await a11yAudit()
  })

  module('a class <body> already has', function (hooks) {
    const existing = 'test-body-class-existing'

    hooks.beforeEach(() => document.body.classList.add(existing))
    hooks.afterEach(() => document.body.classList.remove(existing))

    test('is left alone', async function () {
      const state = new State()
      await render(
        <template>
          {{#if state.shown}}
            {{bodyClass existing}}
            {{bodyClass "test-foo"}}
          {{/if}}
        </template>,
      )
      await bodyClasses().should.include(existing)
      await bodyClasses().should.include('test-foo')

      state.shown = false
      await settled()
      await bodyClasses().should.not.include('test-foo')
      // the helper didn't add it, so it stays
      await bodyClasses().should.include(existing)
      await a11yAudit()
    })
  })
})
