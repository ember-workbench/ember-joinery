import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, attributes, selectors, the } from '@ember-joinery/test-support'
import {
  FxDisclosure,
  FxList,
  FxToggle,
  FxToolbar,
} from 'test-app/tests/fixtures/harness/components'
import {
  FxDisclosureHarness,
  FxListHarness,
  FxToggleHarness,
  FxToolbarHarness,
} from 'test-app/tests/fixtures/harness/harnesses'
import { StandardFormatBar } from 'test-app/tests/fixtures/harness/standard-decorators'
import {
  ControlHarness,
  FormatBar,
  ItalicHarness,
  PortalMenu,
  TopLayerMenu,
} from 'test-app/tests/helpers/harnesses/harness'

/** Two toolbars, each with a toggle named "bold", and a disclosure in the first. */
const TwoToolbars = <template>
  <FxToolbar @name="other" @label="Other">
    <FxToggle @name="bold">Other bold</FxToggle>
  </FxToolbar>
  <FxToolbar @name="format" @label="Format">
    <FxToggle @name="bold">Bold</FxToggle>
    <FxToggle @name="italic">Italic</FxToggle>
    <FxDisclosure @name="more" @label="More" />
  </FxToolbar>
</template>

const labels = (harnesses: FxToggleHarness[]) => harnesses.map(toggle => toggle.label)

module('Integration | test-support | Harness', function (hooks) {
  setupRenderingTest(hooks)

  test('it finds its component by data-test-jn, live on every read', async function (assert) {
    class State {
      @tracked shown = true
    }
    const state = new State()
    const toggle = new FxToggleHarness()
    // a harness can be made before anything renders
    await toggle.read('exists').should.be.false()

    await render(
      <template>
        {{#if state.shown}}
          <FxToggle>Bold</FxToggle>
        {{/if}}
      </template>,
    )

    await toggle.read('exists').should.be.true()
    await toggle.attributeOf('element', attributes.component).should.equal('fx-toggle')
    const first = toggle.element
    await toggle.click()
    // subclasses read state through ARIA
    await toggle.read('isPressed').should.be.true()

    state.shown = false
    await settled()
    // exists is false once the component is gone
    await toggle.read('exists').should.be.false()
    assert.throws(() => toggle.element, /Joinery harness: no fx-toggle found/)

    state.shown = true
    await settled()
    // the same harness finds the new element
    await the(toggle.element).should.not.equal(first)
    // and reads the new instance
    await toggle.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('it scopes by data-test-jn-name, and static named sets the default', async function (assert) {
    await render(
      <template>
        <FxToggle>Underline</FxToggle>
        <FxToggle @name="bold">Bold</FxToggle>
        <FxToggle @name="italic">Italic</FxToggle>
      </template>,
    )

    // unnamed: the first instance
    await new FxToggleHarness().read('label').should.equal('Underline')
    // by @name
    await new FxToggleHarness('italic').read('label').should.equal('Italic')
    // by options
    await new FxToggleHarness({ name: 'bold' }).read('label').should.equal('Bold')
    // by position
    await new FxToggleHarness({ index: 2 }).read('label').should.equal('Italic')
    // static named is the default name
    await new ItalicHarness().read('label').should.equal('Italic')
    // a name given wins over it
    await new ItalicHarness('bold').read('label').should.equal('Bold')

    await the(labels(FxToggleHarness.findAll())).should.eql(['Underline', 'Bold', 'Italic'])
    await the(labels(FxToggleHarness.findAll('bold'))).should.eql(['Bold'])
    // findAll uses static named too
    await the(labels(ItalicHarness.findAll())).should.eql(['Italic'])

    assert.throws(
      () => new FxToggleHarness({ index: 5 }).element,
      /no fx-toggle #6 found \(there are only 3\)/,
    )
    assert.throws(() => new FxToggleHarness('strike').element, /no fx-toggle "strike" found/)
    await a11yAudit()
  })

  test('it checks it is pointed at the component it drives', async function (assert) {
    await render(
      <template>
        <FxDisclosure @name="more" @label="More" />
        <FxToggle @name="bold">Bold</FxToggle>
        <FxList @name="bold" @items={{array "a"}} />
      </template>,
    )

    assert.throws(
      () => new FxToggleHarness('more').element,
      /Joinery harness: the component named "more" is a "fx-disclosure"; this harness drives "fx-toggle"/,
    )
    assert.throws(
      () => new FxToggleHarness('more').exists,
      /is a "fx-disclosure"/,
      'exists is for absence; a mismatch still fails',
    )
    // when two components share a name, it finds the one it drives
    await new FxListHarness('bold').tagNameOf('element').should.equal('ul')
    // the base class drives any component
    await new Harness('more')
      .attributeOf('element', attributes.component)
      .should.equal('fx-disclosure')
    // a harness can drive several kinds
    await the(ControlHarness.findAll()).should.have.length(2)
    await new ControlHarness('bold').tagNameOf('element').should.equal('button')
    assert.throws(
      () => new FxDisclosureHarness('bold').element,
      /the component named "bold" is a "fx-toggle"; this harness drives "fx-disclosure"/,
    )
    await a11yAudit()
  })

  test('@child declares children: created once, kept, and scoped to the parent', async function () {
    await render(TwoToolbars)

    const bar = new FormatBar()
    // a child is the same object on every read
    await the(bar.bold).should.equal(bar.bold)
    // child() shares the cache
    await the(bar.child(FxToggleHarness, 'bold')).should.equal(bar.bold)
    await the(bar.child(FxToggleHarness, 'italic')).should.not.equal(bar.bold)
    await the(bar.bold instanceof FxToggleHarness).should.be.true()

    await bar.bold.click()
    // it drives the toggle inside its parent
    await bar.bold.read('isPressed').should.be.true()
    const other = new FxToggleHarness({ name: 'bold', within: new FxToolbarHarness('other') })
    // and not the same-named toggle elsewhere
    await other.read('isPressed').should.be.false()
    // by position inside the parent
    await bar.second.read('label').should.equal('Italic')
    // unnamed: the first one
    await bar.more.textOf('trigger').should.equal('More')
    // it describes itself for error messages
    await the(String(bar.bold)).should.equal('fx-toggle "bold" in fx-toolbar "format"')
    await a11yAudit()
  })

  test('@child works as a standard accessor decorator', async function () {
    const accessor = Object.getOwnPropertyDescriptor(StandardFormatBar.prototype, 'bold')
    // compiled as a standard auto-accessor
    await the(typeof accessor?.set).should.equal('function')

    await render(TwoToolbars)

    const bar = new StandardFormatBar()
    // a child is the same object on every read
    await the(bar.bold).should.equal(bar.bold)
    // child() shares the cache
    await the(bar.child(FxToggleHarness, 'bold')).should.equal(bar.bold)
    await bar.bold.click()
    await bar.bold.read('isPressed').should.be.true()
    // the other toolbar comes first
    await new FxToggleHarness('bold').read('isPressed').should.be.false()
    await bar.second.read('label').should.equal('Italic')
    await bar.more.textOf('trigger').should.equal('More')
    await a11yAudit()
  })

  test('find() makes one-off harnesses, and findAll() one per instance', async function () {
    await render(TwoToolbars)
    const bar = new FormatBar()

    const bold = bar.find(FxToggleHarness, 'bold')
    // a new harness each call
    await the(bar.find(FxToggleHarness, 'bold')).should.not.equal(bold)
    // for the same element
    await the(bold.element).should.equal(bar.bold.element)
    await bar.find(FxToggleHarness, { index: 1 }).read('label').should.equal('Italic')
    // a lookup that finds nothing
    await bar.find(FxToggleHarness, 'strike').read('exists').should.be.false()

    const all = bar.findAll(FxToggleHarness)
    // only the instances inside the parent
    await the(labels(all)).should.eql(['Bold', 'Italic'])
    await all[1]!.click()
    // each drives its own instance
    await bar.find(FxToggleHarness, 'italic').read('isPressed').should.be.true()
    await the(labels(bar.findAll(FxToggleHarness, 'italic'))).should.eql(['Italic'])
    // the static findAll searches the test
    await the(FxToggleHarness.findAll()).should.have.length(3)
    await the(new FormatBar().findAll(FxListHarness)).should.have.length(0)
    await a11yAudit()
  })

  test('parts belong to their own instance, and data-test-jn-value picks one', async function (assert) {
    const hasInner = (item: string) => item === 'b'

    await render(
      <template>
        <FxList @name="outer" @items={{array "a" "b" "c"}} as |item|>
          {{#if (hasInner item)}}
            <FxList @name="inner" @items={{array "b1" "b2"}} />
          {{/if}}
        </FxList>
      </template>,
    )

    const outer = new FxListHarness('outer')
    const inner = outer.find(FxListHarness)
    // a nested instance keeps its own parts
    await outer.read('items').should.eql(['a', 'b', 'c'])
    // children are found at any depth
    await inner.read('items').should.eql(['b1', 'b2'])
    await the(outer.parts('item')).should.have.length(3)
    // the first part
    await outer.attributeOf(outer.part('item'), attributes.value).should.equal('a')
    // one part by value
    await outer.textOf(outer.part('item', 'c')).should.equal('c')
    // not the nested list's part
    await the(outer.queryPart('item', 'b1')).should.be.null()
    await inner.textOf(inner.part('item', 'b1')).should.equal('b1')
    // unnamed: the first in the document
    await new FxListHarness().read('items').should.have.length(3)
    assert.throws(
      () => outer.part('item', 'z'),
      /Joinery harness: no "item" part "z" found in fx-list "outer"/,
    )
    assert.throws(() => outer.part('header'), /no "header" part found in fx-list "outer"/)
    await a11yAudit()
  })

  test('it follows owned parts into the top layer', async function () {
    await render(
      <template>
        <FxDisclosure @name="more" @label="More" @layer="popover">
          <FxToggle @name="wrap">Wrap text</FxToggle>
        </FxDisclosure>
      </template>,
    )

    const menu = new TopLayerMenu()
    await menu.read('isOpen').should.be.false()
    // closed, the content is rendered hidden
    await menu.read('isContentShown').should.be.false()

    await menu.toggle()
    await menu.read('isOpen').should.be.true()
    // open, the content is in the top layer
    await menu.read('isContentShown').should.be.true()
    // and names its root
    await menu.attributeOf('content', attributes.owner).should.equal(menu.element.id)
    await menu.wrap.click()
    // a child inside the owned part
    await menu.wrap.read('isPressed').should.be.true()
    await a11yAudit()
  })

  test('it follows owned parts through portals', async function () {
    await render(
      <template>
        <FxDisclosure @name="more" @label="More" @layer="portal">
          <FxToggle @name="wrap">Wrap text</FxToggle>
          <FxDisclosure @name="nested" @label="Nested" @layer="portal">
            <FxToggle @name="deep">Deep</FxToggle>
          </FxDisclosure>
        </FxDisclosure>
        <FxDisclosure @name="other" @label="Other" />
      </template>,
    )

    const menu = new PortalMenu()
    await menu.toggle()
    const content = menu.content
    // the content is portalled to <body>
    await the(content.parentElement).should.equal(document.body)
    // outside the root element tests render into
    await the((getRootElement() as Element).contains(content)).should.be.false()

    await menu.wrap.click()
    // a child inside the portalled part
    await menu.wrap.read('isPressed').should.be.true()
    // a lookup from the test follows owners too
    await new FxToggleHarness('wrap').read('isPressed').should.be.true()
    // another component doesn't see it
    await new FxDisclosureHarness('other')
      .find(FxToggleHarness, 'wrap')
      .read('exists')
      .should.be.false()

    await menu.nested.toggle()
    // owners are followed at any depth
    await menu.find(FxToggleHarness, 'deep').read('exists').should.be.true()
    // the nested disclosure's content is its own part, not the outer one's
    await the(menu.parts('content').map(part => part.id)).should.eql([content.id])
    await menu.textOf('deepButton').should.equal('Deep')
    await a11yAudit()
  })

  test('a missing parent makes its children missing, with a clear message', async function (assert) {
    await render(TwoToolbars)

    const missing = new FormatBar('nope')
    await missing.read('exists').should.be.false()
    // a child of a missing parent is missing too
    await missing.bold.read('exists').should.be.false()
    assert.throws(() => missing.bold.element, /no fx-toolbar "nope" found/)
    assert.throws(() => missing.findAll(FxToggleHarness), /no fx-toolbar "nope" found/)
    await a11yAudit()
  })

  test('selectors build the data-test-jn selectors', async function () {
    await the(attributes).should.eql({
      component: 'data-test-jn',
      name: 'data-test-jn-name',
      part: 'data-test-jn-part',
      owner: 'data-test-jn-owner',
      value: 'data-test-jn-value',
      wrapper: 'data-test-jn-wrapper',
    })
    await the(selectors.component()).should.equal('[data-test-jn]')
    await the(selectors.component('dialog')).should.equal('[data-test-jn="dialog"]')
    await the(selectors.component('dialog', 'edit-profile')).should.equal(
      '[data-test-jn="dialog"][data-test-jn-name="edit-profile"]',
    )
    await the(selectors.name('save')).should.equal('[data-test-jn-name="save"]')
    await the(selectors.part('trigger')).should.equal('[data-test-jn-part="trigger"]')
    await the(selectors.owner('ember12')).should.equal('[data-test-jn-owner="ember12"]')
    await the(selectors.value('a"b\\c')).should.equal('[data-test-jn-value="a\\"b\\\\c"]')

    const { part } = selectors
    // the functions work detached
    await the(part()).should.equal('[data-test-jn-part]')

    const awkward = 'say "hi" \\ bye'
    await render(<template><FxList @name="awkward" @items={{array awkward}} /></template>)
    const list = new FxListHarness('awkward')
    // quotes and backslashes are escaped
    await the(list.part('item').matches(selectors.value(awkward))).should.be.true()
    await list.tagNameOf(list.part('item', awkward)).should.equal('li')
    await a11yAudit()
  })
})
