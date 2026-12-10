import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { joinTokens, part } from '@ember-joinery/primitives/part'
import {
  FxPrimitiveDisclosure,
  FxPrimitiveDisclosureHarness,
} from 'test-app/tests/fixtures/primitives/disclosure'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | part', function (hooks) {
  setupRenderingTest(hooks)

  test("a part's own component renders the part's attributes", async function () {
    await render(
      <template>
        <FxPrimitiveDisclosure as |d|>
          <d.Trigger class="mine">Details</d.Trigger>
          <d.Content>The details.</d.Content>
        </FxPrimitiveDisclosure>
      </template>,
    )
    const disclosure = new FxPrimitiveDisclosureHarness()
    await disclosure.tagNameOf('trigger').should.equal('button')
    await disclosure.classesOf('trigger').should.include('mine')
    await disclosure.attributeOf('trigger', 'data-state').should.equal('closed')
    await disclosure.attributeOf('trigger', 'aria-controls').should.be.null()
    await disclosure.read('isOpen').should.be.false()

    await disclosure.toggle()
    await disclosure.read('isOpen').should.be.true()
    await disclosure.attributeOf('trigger', 'data-state').should.equal('open')
    await disclosure.attributeOf('trigger', 'aria-controls').should.equal(disclosure.content!.id)
    await disclosure.textOf('content').should.equal('The details.')

    await disclosure.toggle()
    // removed again
    await disclosure.attributeOf('trigger', 'aria-controls').should.be.null()
    await disclosure.read('content').should.be.null()
    await a11yAudit()
  })

  test('@as renders the part as another element', async function () {
    await render(
      <template>
        <FxPrimitiveDisclosure as |d|>
          <d.Trigger @as="span" role="button" tabindex="0">Details</d.Trigger>
          <d.Content>The details.</d.Content>
        </FxPrimitiveDisclosure>
      </template>,
    )
    const disclosure = new FxPrimitiveDisclosureHarness()
    await disclosure.tagNameOf('trigger').should.equal('span')
    await disclosure.toggle()
    await disclosure.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('the yielded modifier makes any element the part', async function () {
    await render(
      <template>
        <FxPrimitiveDisclosure as |d|>
          <a href="#details" {{d.trigger}}>Details</a>
          <d.Content>The details.</d.Content>
          {{#if d.isOpen}}<p data-test-open>Open</p>{{/if}}
        </FxPrimitiveDisclosure>
      </template>,
    )
    const disclosure = new FxPrimitiveDisclosureHarness()
    await disclosure.tagNameOf('trigger').should.equal('a')
    await disclosure.attributeOf('trigger', 'href').should.equal('#details')
    await disclosure.attributeOf('trigger', 'data-slot').should.equal('disclosure-trigger')

    await disclosure.toggle()
    await disclosure.read('isOpen').should.be.true()
    await fixture('open').textOf().should.equal('Open')
    await a11yAudit()
  })

  test('the yielded modifier works on a component, such as LinkTo', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <FxPrimitiveDisclosure as |d|>
          <LinkTo @route="index" {{d.trigger}}>Details</LinkTo>
        </FxPrimitiveDisclosure>
      </template>,
    )
    const disclosure = new FxPrimitiveDisclosureHarness()
    await disclosure.tagNameOf('trigger').should.equal('a')
    await disclosure.attributeOf('trigger', 'href').should.equal('/')
    await disclosure.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await disclosure.attributeOf('trigger', 'data-test-jn-part').should.equal('trigger')
    await a11yAudit()
  })

  test('attributes it stops setting go back to the element’s own', async function () {
    class State {
      @tracked titled = false
      @tracked classes = 'one two'
    }
    const state = new State()
    const labelled = part(() => ({
      attributes: { title: state.titled ? 'From the part' : undefined, 'data-on': state.titled },
      class: state.classes,
    }))

    await render(
      <template>
        <span title="Own" class="own two" data-test-span {{labelled}}>Text</span>
      </template>,
    )
    const target = fixture('span')
    await target.attributeOf('element', 'title').should.equal('Own')
    await target.attributeOf('element', 'data-on').should.be.null()
    await target.classesOf().should.include('one')
    await target.classesOf().should.include('two')
    await target.classesOf().should.include('own')

    state.titled = true
    state.classes = 'three'
    await settled()
    await target.attributeOf('element', 'title').should.equal('From the part')
    await target.attributeOf('element', 'data-on').should.equal('')
    await target.classesOf().should.include('three')
    // a class it dropped is removed
    await target.classesOf().should.not.include('one')
    // a class the element had stays
    await target.classesOf().should.include('two')
    await target.classesOf().should.include('own')

    state.titled = false
    await settled()
    // the original comes back
    await target.attributeOf('element', 'title').should.equal('Own')
    await target.attributeOf('element', 'data-on').should.be.null()
    await a11yAudit()
  })

  test("the part's classes and attributes stay when the element's own re-render", async function () {
    class State {
      @tracked classes = 'one'
      @tracked title = 'Own'
      @tracked expanded = false
    }
    const state = new State()
    const trigger = part(() => ({
      attributes: { title: 'From the part', 'aria-expanded': String(state.expanded) },
      class: 'jn-trigger',
    }))

    await render(
      <template>
        <button
          type="button"
          class={{state.classes}}
          title={{state.title}}
          data-test-button
          {{trigger}}
        >
          Go
        </button>
      </template>,
    )
    const target = fixture('button')
    await target.classesOf().should.include('one')
    await target.classesOf().should.include('jn-trigger')
    await target.attributeOf('element', 'title').should.equal('From the part')

    // As LinkTo's `active` class does on a route change: only the element's own change.
    state.classes = 'two'
    state.title = 'Own, changed'
    await settled()
    await target.classesOf().should.include('two')
    await target.classesOf().should.not.include('one')
    // the part's class is put back
    await target.classesOf().should.include('jn-trigger')
    // the part's attribute still wins
    await target.attributeOf('element', 'title').should.equal('From the part')

    // Both at once: the element's class and the part's state change in one render.
    state.classes = 'three'
    state.expanded = true
    await settled()
    await target.classesOf().should.include('three')
    await target.classesOf().should.include('jn-trigger')
    await target.attributeOf('element', 'aria-expanded').should.equal('true')
    await a11yAudit()
  })

  test('an attribute it stops setting goes back to the element’s current value', async function () {
    class State {
      @tracked titled = true
      @tracked title = 'First'
    }
    const state = new State()
    const labelled = part(() => ({
      attributes: { title: state.titled ? 'From the part' : undefined },
    }))

    await render(
      <template>
        <span title={{state.title}} data-test-span {{labelled}}>Text</span>
      </template>,
    )
    const target = fixture('span')
    state.title = 'Second'
    await settled()
    await target.attributeOf('element', 'title').should.equal('From the part')

    state.titled = false
    await settled()
    // the element's value now, not its first
    await target.attributeOf('element', 'title').should.equal('Second')

    state.titled = true
    await settled()
    state.title = 'Third'
    await settled()
    state.titled = false
    await settled()
    await target.attributeOf('element', 'title').should.equal('Third')
    await a11yAudit()
  })

  test("an attribute given as a function merges with the element's own", async function () {
    class State {
      @tracked mine: string | undefined = 'part-hint'
      @tracked own = 'caller-hint'
    }
    const state = new State()
    const described = part(() => {
      const mine = state.mine
      return { attributes: { 'aria-describedby': own => joinTokens(mine, own) } }
    })

    await render(
      <template>
        <p id="part-hint">From the part.</p>
        <p id="caller-hint">From the caller.</p>
        <p id="other-hint">From the caller, later.</p>
        <span aria-describedby={{state.own}} data-test-span {{described}}>Text</span>
      </template>,
    )
    const target = fixture('span')
    // both, in order
    await target.attributeOf('element', 'aria-describedby').should.equal('part-hint caller-hint')

    state.own = 'other-hint'
    await settled()
    // the element's own re-rendered
    await target.attributeOf('element', 'aria-describedby').should.equal('part-hint other-hint')

    state.mine = undefined
    await settled()
    // only the own left
    await target.attributeOf('element', 'aria-describedby').should.equal('other-hint')

    state.mine = 'part-hint other-hint'
    await settled()
    // joinTokens drops repeats
    await target.attributeOf('element', 'aria-describedby').should.equal('part-hint other-hint')
    // nothing at all: no attribute
    await the(joinTokens(null, undefined, '')).should.be.undefined()
    await a11yAudit()
  })

  test('two parts on one element: the last to set an attribute wins', async function () {
    class State {
      @tracked open = false
    }
    const state = new State()
    const dialogTrigger = part(() => ({
      attributes: { 'data-state': state.open ? 'open' : 'closed', 'aria-haspopup': 'dialog' },
      class: 'jn-dialog-trigger',
    }))
    const tooltipTrigger = part(() => ({
      attributes: { 'data-state': 'delayed-open' },
      class: 'jn-tooltip-trigger',
    }))

    await render(
      <template>
        <button type="button" data-test-button {{dialogTrigger}} {{tooltipTrigger}}>Open</button>
      </template>,
    )
    const target = fixture('button')
    await target.attributeOf('element', 'data-state').should.equal('delayed-open')
    await target.classesOf().should.include('jn-dialog-trigger')
    await target.classesOf().should.include('jn-tooltip-trigger')

    state.open = true
    await settled()
    // the dialog trigger set it last
    await target.attributeOf('element', 'data-state').should.equal('open')
    await target.attributeOf('element', 'aria-haspopup').should.equal('dialog')
    await a11yAudit()
  })

  test("the caller's listener comes first, and can stop the part's", async function () {
    const calls: string[] = []
    const counted = part(() => ({ on: { click: () => calls.push('part') } }))
    const mine = (event: MouseEvent) => {
      calls.push('mine')
      if ((event.currentTarget as HTMLElement).id === 'stop') event.preventDefault()
    }

    await render(
      <template>
        <button id="go" type="button" data-test-go {{on "click" mine}} {{counted}}>Go</button>
        <button id="stop" type="button" data-test-stop {{on "click" mine}} {{counted}}>
          Stop
        </button>
      </template>,
    )
    await fixture('go').locate().click()
    await the(calls).should.eql(['mine', 'part'])
    await fixture('stop').locate().click()
    // preventDefault() skipped the part
    await the(calls).should.eql(['mine', 'part', 'mine'])
    await a11yAudit()
  })

  test('a part can take arguments, and hear when its element comes and goes', async function () {
    class State {
      @tracked items = ['apple', 'pear']
    }
    const state = new State()
    const seen: string[] = []
    const item = part((named: { value: string }) => ({
      attributes: { 'data-test-jn-value': named.value, 'data-test-jn-part': 'item' },
      element: element => {
        seen.push(`+${element.textContent}`)
        return () => seen.push(`-${element.textContent}`)
      },
    }))

    await render(
      <template>
        <ul>
          {{#each state.items as |name|}}
            <li data-test-item {{item value=name}}>{{name}}</li>
          {{/each}}
        </ul>
      </template>,
    )
    await the(fixture('item').elements.map(li => li.getAttribute('data-test-jn-value'))).should.eql(
      ['apple', 'pear'],
    )

    state.items = ['pear']
    await settled()
    // installed once each, cleaned up once
    await the(seen).should.eql(['+apple', '+pear', '-apple'])
    await fixture('item').attributeOf('element', 'data-test-jn-value').should.equal('pear')
    await a11yAudit()
  })
})
