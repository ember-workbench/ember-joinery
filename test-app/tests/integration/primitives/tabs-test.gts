import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Tabs } from '@ember-joinery/primitives/tabs'
import { TabsHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

class Values {
  @tracked value = 'b'
  @tracked disabled = false
  @tracked showThird = true
}

module('Integration | primitives | tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('it ties each tab to its panel through ARIA, as Radix does', async function () {
    await render(
      <template>
        <Tabs @name="fruit" @defaultValue="apple" as |t|>
          <t.List aria-label="Fruit">
            <t.Trigger @value="apple">Apple</t.Trigger>
            <t.Trigger @value="banana">Banana</t.Trigger>
          </t.List>
          <t.Content @value="apple">Red</t.Content>
          <t.Content @value="banana">Yellow</t.Content>
        </Tabs>
      </template>,
    )
    const fruit = new TabsHarness('fruit')
    await fruit.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await fruit.attributeOf('list', 'role').should.equal('tablist')
    await fruit.attributeOf('list', 'aria-orientation').should.equal('horizontal')
    await fruit.attributeOf('list', 'data-orientation').should.equal('horizontal')
    // the list takes the tab stop until a tab has had focus
    await fruit.attributeOf('list', 'tabindex').should.equal('0')
    await fruit.read('listLabel').should.equal('Fruit')
    await fruit.read('orientation').should.equal('horizontal')
    await fruit.read('tabValues').should.eql(['apple', 'banana'])
    // the primitive has no variant
    await fruit.read('variant').should.equal(null)

    const apple = fruit.trigger('apple')
    const red = fruit.content('apple')
    await fruit.tagNameOf(apple).should.equal('button')
    await fruit.attributeOf(apple, 'type').should.equal('button')
    await fruit.attributeOf(apple, 'role').should.equal('tab')
    await fruit.attributeOf(apple, 'aria-selected').should.equal('true')
    await fruit.attributeOf(apple, 'aria-controls').should.equal(red.id)
    await fruit.attributeOf(apple, 'data-state').should.equal('active')
    await fruit.attributeOf(apple, 'data-orientation').should.equal('horizontal')
    await fruit.attributeOf(apple, 'tabindex').should.equal('-1')
    await fruit.attributeOf(apple, 'data-disabled').should.be.null()
    await fruit.attributeOf(red, 'role').should.equal('tabpanel')
    await fruit.attributeOf(red, 'aria-labelledby').should.equal(apple.id)
    // a panel with nothing to focus can still be reached
    await fruit.attributeOf(red, 'tabindex').should.equal('0')
    await fruit.attributeOf(red, 'data-state').should.equal('active')
    await fruit.attributeOf(red, 'data-orientation').should.equal('horizontal')
    await fruit.attributeOf(red, 'hidden').should.be.null()
    await fruit.textOf(red).should.equal('Red')
    await fruit.attributeOf(fruit.trigger('banana'), 'aria-selected').should.equal('false')
    await fruit.attributeOf(fruit.trigger('banana'), 'data-state').should.equal('inactive')
    // the panel stays, so aria-controls names an element
    await fruit.attributeOf(fruit.content('banana'), 'hidden').should.equal('')
    await fruit.attributeOf(fruit.content('banana'), 'data-state').should.equal('inactive')
    // its block renders only while it is selected
    await fruit.textOf(fruit.content('banana')).should.equal('')
    await fruit.read('selected').should.equal('apple')
    await fruit.read('panelText').should.equal('Red')
    await fruit.read('label', 'banana').should.equal('Banana')
    await a11yAudit()
  })

  test('uncontrolled: a click selects a tab and shows its panel', async function () {
    const changes: string[] = []
    const record = (value: string, previous: string) => changes.push(`${previous} → ${value}`)
    await render(
      <template>
        <Tabs @defaultValue="account" @onValueChange={{record}} as |t|>
          <t.List aria-label="Settings">
            <t.Trigger @value="account">Account</t.Trigger>
            <t.Trigger @value="password">Password</t.Trigger>
          </t.List>
          <t.Content @value="account">Make changes to your account here.</t.Content>
          <t.Content @value="password">Change your password here.</t.Content>
        </Tabs>
      </template>,
    )
    const settings = new TabsHarness()
    await settings.read('panelText').should.equal('Make changes to your account here.')
    await settings.select('password')
    await settings.read('selected').should.equal('password')
    await settings.read('isShown', 'password').should.be.true()
    await settings.read('isShown', 'account').should.be.false()
    await settings.read('panelText').should.equal('Change your password here.')
    await settings.select('password')
    // with the value before, and once
    await the(changes).should.eql(['account → password'])
    await a11yAudit()
  })

  test('controlled: @value decides, and @onValueChange hears what was asked', async function () {
    const state = new Values()
    const asked: string[] = []
    const ask = (value: string) => asked.push(value)
    const accept = (value: string) => (state.value = value)
    await render(
      <template>
        <Tabs @name="ignored" @value={{state.value}} @onValueChange={{ask}} as |t|>
          <t.List aria-label="Ignored">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
          </t.List>
          <t.Content @value="a">Panel A</t.Content>
          <t.Content @value="b">Panel B</t.Content>
        </Tabs>
        <Tabs @name="followed" @value={{state.value}} @onValueChange={{accept}} as |t|>
          <t.List aria-label="Followed">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const ignored = new TabsHarness('ignored')
    const followed = new TabsHarness('followed')
    await ignored.read('selected').should.equal('b')
    await ignored.select('a')
    await the(asked).should.eql(['a'])
    // it stays where @value puts it
    await ignored.read('selected').should.equal('b')

    await followed.select('a')
    await followed.read('selected').should.equal('a')
    // both follow @value
    await ignored.read('selected').should.equal('a')
    await ignored.read('panelText').should.equal('Panel A')

    state.value = 'b'
    await rerender()
    await followed.read('selected').should.equal('b')
    await a11yAudit()
  })

  test('with no value, the first tab that is not disabled is selected, as in ember-primitives', async function () {
    const state = new Values()
    await render(
      <template>
        <Tabs @name="first" as |t|>
          <t.List aria-label="First">
            <t.Trigger @value="off" @disabled={{true}}>Off</t.Trigger>
            <t.Trigger @value="banana">Banana</t.Trigger>
            <t.Trigger @value="apple">Apple</t.Trigger>
          </t.List>
          <t.Content @value="banana">Yellow</t.Content>
          <t.Content @value="apple">Red</t.Content>
        </Tabs>
        <Tabs @name="none" @defaultValue="" as |t|>
          <t.List aria-label="None">
            <t.Trigger @value="a">A</t.Trigger>
          </t.List>
        </Tabs>
        <Tabs @name="missing" @value="nope" as |t|>
          <t.List aria-label="Missing">
            <t.Trigger @value="a">A</t.Trigger>
          </t.List>
        </Tabs>
        <Tabs @name="later" as |t|>
          <t.List aria-label="Later">
            {{#if state.showThird}}
              <t.Trigger @value="third" @disabled={{state.disabled}}>Third</t.Trigger>
            {{/if}}
            <t.Trigger @value="fourth">Fourth</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const first = new TabsHarness('first')
    await first.read('selected').should.equal('banana')
    await first.read('panelText').should.equal('Yellow')
    await first.select('apple')
    // until one is chosen
    await first.read('selected').should.equal('apple')

    // an explicit '' selects none
    await the(new TabsHarness('none').selected).should.equal(null)
    // nor does a value no tab has
    await the(new TabsHarness('missing').selected).should.equal(null)

    const later = new TabsHarness('later')
    await later.read('selected').should.equal('third')
    state.disabled = true
    await settled()
    // the first tab follows the tabs as they change
    await later.read('selected').should.equal('fourth')
    state.disabled = false
    state.showThird = false
    await settled()
    await later.read('selected').should.equal('fourth')
    state.showThird = true
    await settled()
    await later.read('selected').should.equal('third')
    await a11yAudit()
  })

  test('automatic activation: Tab enters on the selected tab, and the arrows select as they move', async function () {
    await render(
      <template>
        <button id="before" type="button" data-test-before>Before</button>
        <Tabs @defaultValue="b" as |t|>
          <t.List aria-label="Letters">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
            <t.Trigger @value="c">C</t.Trigger>
          </t.List>
          <t.Content @value="a">Panel A</t.Content>
          <t.Content @value="b">Panel B</t.Content>
          <t.Content @value="c">Panel C</t.Content>
        </Tabs>
        <button id="after" type="button" data-test-after>After</button>
      </template>,
    )
    const tabs = new TabsHarness()
    await fixture('before').locate().focus()
    await tab()
    // Tab enters on the selected tab
    await tabs.read('focused').should.equal('b')
    await tabs.read('tabStop').should.equal('b')

    await tabs.press('ArrowRight')
    await tabs.read('focused').should.equal('c')
    // focus selects it
    await tabs.read('selected').should.equal('c')
    await tabs.read('panelText').should.equal('Panel C')
    await tabs.press('ArrowRight')
    // and wraps round
    await tabs.read('focused').should.equal('a')
    await tabs.press('ArrowLeft')
    // backwards too
    await tabs.read('focused').should.equal('c')
    await tabs.press('Home')
    await tabs.read('selected').should.equal('a')
    await tabs.press('End')
    await tabs.read('selected').should.equal('c')
    await tabs.press('ArrowDown')
    // a horizontal list ignores up and down
    await tabs.read('focused').should.equal('c')

    await tab()
    // Tab moves on into the panel
    await tabs.isFocusedAt(tabs.content('c')).should.be.true()
    await tab()
    await fixture('after').isFocusedAt().should.be.true()
    await tab({ shift: true })
    await tab({ shift: true })
    // Shift+Tab comes back to the selected tab
    await tabs.read('focused').should.equal('c')
    await a11yAudit()
  })

  test('manual activation: the arrows only move focus; Enter, Space and a click select', async function () {
    await render(
      <template>
        <Tabs @defaultValue="a" @activationMode="manual" as |t|>
          <t.List aria-label="Letters">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
            <t.Trigger @value="c">C</t.Trigger>
          </t.List>
          <t.Content @value="a">Panel A</t.Content>
          <t.Content @value="b">Panel B</t.Content>
          <t.Content @value="c">Panel C</t.Content>
        </Tabs>
      </template>,
    )
    const tabs = new TabsHarness()
    await tabs.focus('a')
    await tabs.press('ArrowRight')
    await tabs.read('focused').should.equal('b')
    // focus alone selects nothing
    await tabs.read('selected').should.equal('a')
    await tabs.read('panelText').should.equal('Panel A')
    await tabs.press('Enter')
    await tabs.read('selected').should.equal('b')
    await tabs.press('ArrowRight')
    await tabs.press(' ')
    // Space selects too
    await tabs.read('selected').should.equal('c')
    await tabs.select('a')
    await tabs.read('selected').should.equal('a')
    await a11yAudit()
  })

  test('vertical: up and down move, left and right do nothing', async function () {
    await render(
      <template>
        <Tabs @defaultValue="account" @orientation="vertical" as |t|>
          <t.List aria-label="Settings">
            <t.Trigger @value="account">Account</t.Trigger>
            <t.Trigger @value="password">Password</t.Trigger>
          </t.List>
          <t.Content @value="account">Account settings</t.Content>
          <t.Content @value="password">Password settings</t.Content>
        </Tabs>
      </template>,
    )
    const tabs = new TabsHarness()
    await tabs.read('orientation').should.equal('vertical')
    await tabs.attributeOf('element', 'data-orientation').should.equal('vertical')
    await tabs.attributeOf(tabs.trigger('account'), 'data-orientation').should.equal('vertical')
    await tabs.attributeOf(tabs.content('account'), 'data-orientation').should.equal('vertical')
    await tabs.focus('account')
    await tabs.press('ArrowRight')
    await tabs.read('focused').should.equal('account')
    await tabs.press('ArrowDown')
    await tabs.read('focused').should.equal('password')
    await tabs.read('selected').should.equal('password')
    await tabs.press('ArrowUp')
    await tabs.read('selected').should.equal('account')
    await a11yAudit()
  })

  test('@loop={{false}} on the list stops the arrows at the ends', async function () {
    await render(
      <template>
        <Tabs @defaultValue="a" as |t|>
          <t.List @loop={{false}} aria-label="Letters">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const tabs = new TabsHarness()
    await tabs.focus('a')
    await tabs.press('ArrowLeft')
    // no wrapping back
    await tabs.read('focused').should.equal('a')
    await tabs.press('ArrowRight')
    await tabs.press('ArrowRight')
    // no wrapping forward
    await tabs.read('focused').should.equal('b')
    await a11yAudit()
  })

  test('right to left, the left arrow moves forward', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Tabs @name="provider" @defaultValue="a" as |t|>
            <t.List aria-label="Provider">
              <t.Trigger @value="a">أ</t.Trigger>
              <t.Trigger @value="b">ب</t.Trigger>
            </t.List>
          </Tabs>
        </DirectionProvider>
        <Tabs @name="own" @dir="rtl" @defaultValue="a" as |t|>
          <t.List aria-label="Own">
            <t.Trigger @value="a">أ</t.Trigger>
            <t.Trigger @value="b">ب</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const provider = new TabsHarness('provider')
    await provider.focus('a')
    await provider.press('ArrowLeft')
    // from the nearest dir
    await provider.read('selected').should.equal('b')

    const own = new TabsHarness('own')
    await own.attributeOf('element', 'dir').should.equal('rtl')
    await own.focus('a')
    await own.press('ArrowLeft')
    // from @dir
    await own.read('selected').should.equal('b')
    await own.press('ArrowRight')
    await own.read('selected').should.equal('a')
    await a11yAudit()
  })

  test('a disabled tab can not be selected, and the arrows pass it by', async function () {
    await render(
      <template>
        <Tabs @defaultValue="home" as |t|>
          <t.List aria-label="Pages">
            <t.Trigger @value="home">Home</t.Trigger>
            <t.Trigger @value="settings" @disabled={{true}}>Disabled</t.Trigger>
            <t.Trigger @value="about">About</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const tabs = new TabsHarness()
    await tabs.read('isDisabled', 'settings').should.be.true()
    await tabs.read('isDisabled', 'home').should.be.false()
    await tabs.attributeOf(tabs.trigger('settings'), 'disabled').should.not.be.null()
    await tabs.attributeOf(tabs.trigger('settings'), 'data-disabled').should.equal('')
    // a button has disabled
    await tabs.attributeOf(tabs.trigger('settings'), 'aria-disabled').should.be.null()
    await tabs.select('settings')
    await tabs.read('selected').should.equal('home')
    await tabs.focus('home')
    await tabs.press('ArrowRight')
    await tabs.read('focused').should.equal('about')
    await a11yAudit()
  })

  test('@forceMount keeps a panel rendered and shown; only data-state says it is inactive', async function () {
    await render(
      <template>
        <Tabs @defaultValue="a" as |t|>
          <t.List aria-label="Letters">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
          </t.List>
          <t.Content @value="a">Panel A</t.Content>
          <t.Content @value="b" @forceMount={{true}}>Panel B</t.Content>
        </Tabs>
      </template>,
    )
    const tabs = new TabsHarness()
    await tabs.textOf(tabs.content('b')).should.equal('Panel B')
    await tabs.attributeOf(tabs.content('b'), 'hidden').should.be.null()
    await tabs.attributeOf(tabs.content('b'), 'data-state').should.equal('inactive')
    await tabs.read('isShown', 'b').should.be.true()
    await a11yAudit()
  })

  test('the modifiers make parts of your own elements', async function () {
    await render(
      <template>
        <Tabs @defaultValue="one" as |t|>
          <ul aria-label="Steps" {{t.list}}>
            <li role="presentation">
              <button type="button" {{t.trigger value="one"}}>One</button>
            </li>
            <li role="presentation">
              <button {{t.trigger value="two"}}>Two</button>
            </li>
            <li role="presentation">
              <button type="submit" {{t.trigger value="three"}}>Three</button>
            </li>
          </ul>
          <section tabindex="-1" {{t.content value="one"}}>Step one</section>
          <section {{t.content value="two"}}>Step two</section>
        </Tabs>
      </template>,
    )
    const tabs = new TabsHarness()
    await tabs.tagNameOf('list').should.equal('ul')
    await tabs.attributeOf('list', 'role').should.equal('tablist')
    await tabs.read('tabValues').should.eql(['one', 'two', 'three'])
    // a button of your own
    await tabs.attributeOf(tabs.trigger('two'), 'type').should.equal('button')
    // unless it has its own type
    await tabs.attributeOf(tabs.trigger('three'), 'type').should.equal('submit')
    await tabs.tagNameOf(tabs.content('one')).should.equal('section')
    await tabs.attributeOf(tabs.content('one'), 'tabindex').should.equal('-1')
    await tabs.attributeOf(tabs.content('two'), 'tabindex').should.equal('0')
    await tabs.attributeOf(tabs.content('two'), 'hidden').should.not.be.null()
    await tabs.select('two')
    await tabs.read('panelText').should.equal('Step two')
    await tabs.attributeOf(tabs.content('one'), 'hidden').should.not.be.null()
    await a11yAudit()
  })

  test('link tabs: focus never selects a link, a click does, and a disabled link stays put', async function () {
    // The links point at this page, and nothing should follow them: stop each navigation
    // once the tabs have seen the click.
    const stay = (event: Event) => event.preventDefault()
    document.addEventListener('click', stay)
    try {
      await render(
        <template>
          <Tabs @name="pages" @defaultValue="a" as |t|>
            <t.List aria-label="Pages">
              <t.Trigger @as="a" @value="a" href="#a">A</t.Trigger>
              <t.Trigger @as="a" @value="b" href="#b">B</t.Trigger>
              <t.Trigger @as="a" @value="c" @disabled={{true}} href="#c">C</t.Trigger>
            </t.List>
            <t.Content @value={{t.value}}>Page {{t.value}}</t.Content>
          </Tabs>
        </template>,
      )
      const pages = new TabsHarness('pages')
      await pages.read('isLink', 'a').should.be.true()
      await pages.tagNameOf(pages.trigger('a')).should.equal('a')
      await pages.attributeOf(pages.trigger('a'), 'role').should.equal('tab')
      await pages.attributeOf(pages.trigger('a'), 'type').should.be.null()
      // a link has no disabled
      await pages.attributeOf(pages.trigger('c'), 'aria-disabled').should.equal('true')
      await pages.attributeOf(pages.trigger('c'), 'disabled').should.be.null()
      await pages.read('isDisabled', 'c').should.be.true()
      // one panel for the routed content
      await pages.read('panelText').should.equal('Page a')

      await pages.focus('a')
      await pages.press('ArrowRight')
      await pages.read('focused').should.equal('b')
      // focus alone does not navigate, so selects nothing
      await pages.read('selected').should.equal('a')

      await pages.select('b')
      // the click that follows the link selects it
      await pages.read('selected').should.equal('b')
      await pages.read('panelText').should.equal('Page b')

      let followed = false
      const follow = (event: Event) => (followed = !event.defaultPrevented)
      pages.trigger('c').addEventListener('click', follow)
      await pages.locate(pages.trigger('c')).click()
      // a disabled link is not followed
      await the(followed).should.be.false()
      await pages.read('selected').should.equal('b')
      await a11yAudit()
    } finally {
      document.removeEventListener('click', stay)
    }
  })

  test('tabs nest: each set keeps its own tabs and panels', async function () {
    await render(
      <template>
        <Tabs @name="outer" @defaultValue="fruit" as |outer|>
          <outer.List aria-label="Food">
            <outer.Trigger @value="fruit">Fruit</outer.Trigger>
            <outer.Trigger @value="veg">Vegetables</outer.Trigger>
          </outer.List>
          <outer.Content @value="fruit">
            <Tabs @name="inner" @defaultValue="apple" as |inner|>
              <inner.List aria-label="Fruit">
                <inner.Trigger @value="apple">Apple</inner.Trigger>
                <inner.Trigger @value="pear">Pear</inner.Trigger>
              </inner.List>
              <inner.Content @value="apple">Crisp</inner.Content>
              <inner.Content @value="pear">Soft</inner.Content>
            </Tabs>
          </outer.Content>
          <outer.Content @value="veg">Carrots</outer.Content>
        </Tabs>
      </template>,
    )
    const outer = new TabsHarness('outer')
    const inner = outer.find(TabsHarness, 'inner')
    // the inner tabs aren't the outer's
    await outer.read('tabValues').should.eql(['fruit', 'veg'])
    await inner.read('tabValues').should.eql(['apple', 'pear'])
    await inner.select('pear')
    await inner.read('panelText').should.equal('Soft')
    await outer.read('selected').should.equal('fruit')
    await inner.press('ArrowRight')
    // the inner arrows stay inside
    await outer.read('selected').should.equal('fruit')
    await outer.select('veg')
    // the inner tabs went with their panel
    await inner.read('exists').should.be.false()
    await outer.read('panelText').should.equal('Carrots')
    await a11yAudit()
  })

  test('the yield: the value, isSelected and select', async function () {
    await render(
      <template>
        <Tabs @defaultValue="a" as |t|>
          <t.List aria-label="Letters">
            <t.Trigger @value="a">A</t.Trigger>
            <t.Trigger @value="b">B</t.Trigger>
          </t.List>
          <output data-value data-test-value>{{t.value}} {{if (t.isSelected "b") "is b"}}</output>
          <button id="pick" type="button" data-test-pick {{on "click" (fn t.select "b")}}>Pick B</button>
        </Tabs>
      </template>,
    )
    await fixture('value').textOf().should.equal('a')
    await fixture('pick').locate().click()
    await fixture('value').textOf().should.equal('b is b')
    await the(new TabsHarness().selected).should.equal('b')
    await a11yAudit()
  })
})
