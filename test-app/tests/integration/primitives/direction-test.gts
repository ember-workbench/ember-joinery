import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import {
  DirectionProvider,
  getDirection,
  isRTL,
  type Direction,
} from '@ember-joinery/primitives/direction'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | direction', function (hooks) {
  setupRenderingTest(hooks)

  test('DirectionProvider sets the direction inside it, and adds no box', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl" class="app" data-test-provider as |dir|>
          <p data-test-text>{{dir}}</p>
        </DirectionProvider>
      </template>,
    )
    const provider = fixture('provider')
    const text = fixture('text')
    await provider.attributeOf('element', 'data-slot').should.equal('direction-provider')
    await provider.attributeOf('element', 'dir').should.equal('rtl')
    // it takes attributes
    await provider.classesOf().should.include('app')
    // no box of its own
    await provider.styleOf('element', 'display').should.equal('contents')
    // it yields the direction
    await text.textOf().should.equal('rtl')
    // content reads it from the document
    await the(getDirection(text.element)).should.equal('rtl')
    // and the layout follows it
    await text.styleOf('element', 'direction').should.equal('rtl')
    await a11yAudit()
  })

  test('@as renders another tag, for phrasing content', async function () {
    await render(
      <template>
        <p>Hello,
          <DirectionProvider @as="span" @dir="rtl" data-test-provider>عالم</DirectionProvider>.</p>
      </template>,
    )
    const provider = fixture('provider')
    await provider.attributeOf('element', 'data-slot').should.equal('direction-provider')
    await provider.tagNameOf().should.equal('span')
    await provider.attributeOf('element', 'dir').should.equal('rtl')
    // still no box
    await provider.styleOf('element', 'display').should.equal('contents')
    await a11yAudit()
  })

  test('@direction wins over @dir, and the default is ltr', async function () {
    class State {
      @tracked direction: Direction | undefined = 'rtl'
    }
    const state = new State()
    await render(
      <template>
        <DirectionProvider @dir="ltr" @direction={{state.direction}} as |dir|>
          <p data-test-text>{{dir}}</p>
        </DirectionProvider>
        <DirectionProvider as |dir|><output data-test-output>{{dir}}</output></DirectionProvider>
      </template>,
    )
    // shadcn's @direction wins
    await fixture('text').textOf().should.equal('rtl')
    // ltr without either
    await fixture('output').textOf().should.equal('ltr')

    state.direction = undefined
    await settled()
    // then @dir
    await fixture('text').textOf().should.equal('ltr')
    await a11yAudit()
  })

  test('getDirection reads the nearest dir, and an explicit one wins', async function () {
    await render(
      <template>
        <div dir="rtl">
          <span data-test-inherits>a</span>
          <DirectionProvider @dir="ltr"><span data-test-nested>b</span></DirectionProvider>
          <p data-test-auto dir="auto">שלום עולם</p>
        </div>
        <span data-test-outside>c</span>
      </template>,
    )
    const element = (id: string) => fixture(id).element
    // inherited from an ancestor
    await the(getDirection(element('inherits'))).should.equal('rtl')
    // the nearest provider wins
    await the(getDirection(element('nested'))).should.equal('ltr')
    // dir="auto" resolves from the text
    await the(getDirection(element('auto'))).should.equal('rtl')
    await the(getDirection(element('outside'))).should.equal('ltr')
    // a component's @dir wins
    await the(getDirection(element('outside'), 'rtl')).should.equal('rtl')
    // an invalid one is ignored
    await the(getDirection(element('inherits'), 'sideways')).should.equal('rtl')
    // with no element, <html>
    await the(getDirection()).should.equal('ltr')
    await the(isRTL(element('inherits'))).should.be.true()
    await the(isRTL(element('nested'))).should.be.false()
    await a11yAudit()
  })

  test('content in the top layer keeps the direction it was rendered in', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div data-test-layer popover="manual">In the top layer</div>
        </DirectionProvider>
      </template>,
    )
    const layer = fixture('layer')
    layer.element.showPopover()
    await the(layer.element.matches(':popover-open')).should.be.true()
    await the(getDirection(layer.element)).should.equal('rtl')
    await layer.styleOf('element', 'direction').should.equal('rtl')
    layer.element.hidePopover()
    await a11yAudit()
  })
})
