import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { type Rendering, rendering as renderingOf } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppWindow, Code } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Icon, Tabs, tabsListAttributes, tabsListClasses } from '@ember-joinery/ember'
import { tab, the } from '@ember-joinery/test-support'
import { TabsView } from 'test-app/tests/helpers/harnesses/components/tabs'

const px = (value: string) => Number.parseFloat(value)

/** A colour, resolved by the browser, to compare two. */
function colour(value: string): string {
  const probe = document.createElement('span')
  probe.style.backgroundColor = value
  document.body.append(probe)
  const resolved = getComputedStyle(probe).backgroundColor
  probe.remove()
  return resolved
}

/** Whether a computed `box-shadow` draws nothing: `none`, or only transparent shadows. */
function noShadow(shadow: string): boolean {
  if (shadow === 'none') return true
  return shadow.split(/,(?![^(]*\))/).every(one => /rgba\(\d+, \d+, \d+, 0\)/.test(one))
}

/**
 * What a part renders, to compare two: the shared rendering()'s (which leaves out what Ember adds
 * before 7.1), less what names the part itself, its id, its panel and its value.
 */
function rendering(element: Element): Rendering {
  const { classes, attributes } = renderingOf(element)
  for (const name of ['id', 'aria-controls', 'data-test-jn-value']) delete attributes[name]
  return { classes, attributes }
}

module('Integration | components | tabs', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Tabs @name="settings" @defaultValue="account" as |t|>
          <t.List aria-label="Settings">
            <t.Trigger @value="account">Account</t.Trigger>
            <t.Trigger @value="password">Password</t.Trigger>
          </t.List>
          <t.Content @value="account">Make changes to your account here.</t.Content>
          <t.Content @value="password">Change your password here.</t.Content>
        </Tabs>
      </template>,
    )
    const settings = new TabsView('settings')
    await settings.classesOf().should.include('jn-tabs')
    await settings.classesOf().should.include('group/tabs')
    await settings.attributeOf('element', 'data-slot').should.equal('tabs')
    await settings.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await settings.classesOf('list').should.include('jn-tabs-list')
    await settings.classesOf('list').should.include('group/tabs-list')
    await settings.classesOf('list').should.include('jn-tabs-list-variant-default')
    await settings.attributeOf('list', 'data-slot').should.equal('tabs-list')
    await settings.attributeOf('list', 'data-variant').should.equal('default')
    await settings.attributeOf('list', 'role').should.equal('tablist')
    await settings.read('variant').should.equal('default')
    for (const trigger of settings.triggers) {
      await settings.classesOf(trigger).should.include('jn-tabs-trigger')
      await settings.attributeOf(trigger, 'data-slot').should.equal('tabs-trigger')
      await settings.attributeOf(trigger, 'role').should.equal('tab')
      await settings.attributeOf(trigger, 'type').should.equal('button')
    }
    await settings.classesOf(settings.content('account')).should.include('jn-tabs-content')
    await settings
      .attributeOf(settings.content('account'), 'data-slot')
      .should.equal('tabs-content')
    await settings.attributeOf(settings.content('account'), 'role').should.equal('tabpanel')
    await settings.read('selected').should.equal('account')
    await settings.read('panelText').should.equal('Make changes to your account here.')
    await settings.select('password')
    await settings.read('panelText').should.equal('Change your password here.')
    await a11yAudit()
  })

  test('its style sheet lays it out and raises the selected tab, without Tailwind', async function () {
    await render(
      <template>
        {{! The colours ease in (transition-all); read where they end. }}
        <style>
          [data-slot="tabs-trigger"] {
            transition: none !important;
          }
        </style>
        <Tabs @defaultValue="overview" as |t|>
          <t.List aria-label="Dashboard">
            <t.Trigger @value="overview">Overview</t.Trigger>
            <t.Trigger @value="analytics">Analytics</t.Trigger>
          </t.List>
          <t.Content @value="overview">Overview</t.Content>
        </Tabs>
      </template>,
    )
    const tabs = new TabsView()
    const root = getComputedStyle(tabs.element)
    await the(root.display).should.equal('flex')
    // data-horizontal:flex-col
    await the(root.flexDirection).should.equal('column')
    // gap-2
    await the(root.rowGap).should.equal('8px')

    const list = getComputedStyle(tabs.list)
    // inline-flex, which a flex item computes as flex; w-fit keeps it to its tabs.
    await the(list.display).should.equal('flex')
    // w-fit
    await the(
      Boolean(tabs.list.getBoundingClientRect().width < tabs.element.getBoundingClientRect().width),
    ).should.be.true()
    // group-data-horizontal/tabs:h-8
    await the(list.height).should.equal('32px')
    // p-[3px]
    await the(list.paddingTop).should.equal('3px')
    // rounded-lg
    await the(list.borderTopLeftRadius).should.equal('10px')
    // bg-muted
    await the(list.backgroundColor).should.equal(colour('var(--muted)'))
    await the(list.color).should.equal(colour('var(--muted-foreground)'))

    const active = getComputedStyle(tabs.trigger('overview'))
    const inactive = getComputedStyle(tabs.trigger('analytics'))
    // h-[calc(100%-1px)] of the list inside its padding
    await the(active.height).should.equal('25px')
    // text-sm
    await the(active.fontSize).should.equal('14px')
    // font-medium
    await the(active.fontWeight).should.equal('500')
    // px-1.5
    await the(active.paddingLeft).should.equal('6px')
    // rounded-md
    await the(active.borderTopLeftRadius).should.equal('8px')
    // data-active:bg-background
    await the(active.backgroundColor).should.equal(colour('var(--background)'))
    // data-active:shadow-sm
    await the(active.boxShadow).should.not.equal('none')
    await the(active.color).should.equal(colour('var(--foreground)'))
    await the(inactive.backgroundColor).should.equal(colour('transparent'))
    await the(noShadow(inactive.boxShadow)).should.be.true()
    // text-sm
    await the(getComputedStyle(tabs.content('overview')).fontSize).should.equal('14px')
    await a11yAudit()
  })

  test('@variant="line" on the list: no bar, and a line under the selected tab', async function () {
    await render(
      <template>
        <style>
          [data-slot="tabs-trigger"],
          [data-slot="tabs-trigger"]::after {
            transition: none !important;
          }
        </style>
        <Tabs @defaultValue="overview" as |t|>
          <t.List @variant="line" aria-label="Dashboard">
            <t.Trigger @value="overview">Overview</t.Trigger>
            <t.Trigger @value="analytics">Analytics</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const tabs = new TabsView()
    await tabs.read('variant').should.equal('line')
    await tabs.classesOf('list').should.include('jn-tabs-list-variant-line')
    const list = getComputedStyle(tabs.list)
    // bg-transparent
    await the(list.backgroundColor).should.equal(colour('transparent'))
    // data-[variant=line]:rounded-none
    await the(list.borderTopLeftRadius).should.equal('0px')
    // gap-1
    await the(list.columnGap).should.equal('4px')

    const active = tabs.trigger('overview')
    await the(getComputedStyle(active).backgroundColor).should.equal(colour('transparent'))
    // no shadow on a line
    await the(noShadow(getComputedStyle(active).boxShadow)).should.be.true()
    const line = getComputedStyle(active, '::after')
    // the line shows under the selected tab
    await the(line.opacity).should.equal('1')
    // h-0.5
    await the(line.height).should.equal('2px')
    await the(line.bottom).should.equal('-5px')
    await the(line.backgroundColor).should.equal(colour('var(--foreground)'))
    await the(getComputedStyle(tabs.trigger('analytics'), '::after').opacity).should.equal('0')
    await a11yAudit()
  })

  test('vertical: the list stacks beside the panels, and up and down move between tabs', async function () {
    await render(
      <template>
        <style>
          [data-slot="tabs-trigger"]::after {
            transition: none !important;
          }
        </style>
        <Tabs @name="ltr" @defaultValue="account" @orientation="vertical" as |t|>
          <t.List @variant="line" aria-label="Settings">
            <t.Trigger @value="account">Account</t.Trigger>
            <t.Trigger @value="notifications">Notifications</t.Trigger>
          </t.List>
          <t.Content @value="account">Account</t.Content>
        </Tabs>
        <DirectionProvider @dir="rtl">
          <Tabs @name="rtl" @defaultValue="account" @orientation="vertical" as |t|>
            <t.List @variant="line" aria-label="الإعدادات">
              <t.Trigger @value="account">الحساب</t.Trigger>
              <t.Trigger @value="notifications">الإشعارات</t.Trigger>
            </t.List>
          </Tabs>
        </DirectionProvider>
      </template>,
    )
    const ltr = new TabsView('ltr')
    await ltr.read('orientation').should.equal('vertical')
    // no flex-col
    await ltr.styleOf('element', 'flex-direction').should.equal('row')
    const list = getComputedStyle(ltr.list)
    // group-data-vertical/tabs:flex-col
    await the(list.flexDirection).should.equal('column')
    const [account, notifications] = ltr.triggers
    // w-full: every tab as wide as the list
    await the(account!.getBoundingClientRect().width).should.equal(
      notifications!.getBoundingClientRect().width,
    )
    await the(flexAlignment(getComputedStyle(account!).justifyContent)).should.equal('flex-start')
    const line = getComputedStyle(account!, '::after')
    // w-0.5: the line runs down the side
    await the(line.width).should.equal('2px')
    // -end-1: on the inline end
    await the(line.right).should.equal('-4px')

    const rtl = new TabsView('rtl')
    // right to left, the inline end is on the left
    await the(getComputedStyle(rtl.trigger('account'), '::after').left).should.equal('-4px')

    await ltr.focus('account')
    await ltr.press('ArrowDown')
    await ltr.read('selected').should.equal('notifications')
    await a11yAudit()
  })

  test('disabled and icons: a disabled tab is dimmed, and an icon sizes itself', async function () {
    await render(
      <template>
        <Tabs @defaultValue="preview" as |t|>
          <t.List aria-label="View">
            <t.Trigger @value="preview"><Icon @icon={{AppWindow}} /> Preview</t.Trigger>
            <t.Trigger @value="code"><Icon @icon={{Code}} /> Code</t.Trigger>
            <t.Trigger @value="off" @disabled={{true}}>Disabled</t.Trigger>
          </t.List>
        </Tabs>
      </template>,
    )
    const tabs = new TabsView()
    await tabs.read('isDisabled', 'off').should.be.true()
    // disabled:opacity-50
    await the(getComputedStyle(tabs.trigger('off')).opacity).should.equal('0.5')
    await the(getComputedStyle(tabs.trigger('off')).pointerEvents).should.equal('none')
    // size-4
    await tabs.styleOf(tabs.iconIn('preview'), 'width').should.equal('16px')
    // gap-1.5
    await the(getComputedStyle(tabs.trigger('preview')).columnGap).should.equal('6px')
    await tabs.read('label', 'code').should.equal('Code')
    await a11yAudit()
  })

  test('the modifiers render what the components do, on your own elements', async function () {
    await render(
      <template>
        <Tabs @defaultValue="a" as |t|>
          <t.List @variant="line" aria-label="Components" data-case="component">
            <t.Trigger @value="a" data-case="component">A</t.Trigger>
          </t.List>
          <div aria-label="Modifiers" data-case="modifier" {{t.list variant="line"}}>
            <button type="button" data-case="modifier" {{t.trigger value="b"}}>B</button>
          </div>
          <t.Content @value="a" data-case="component">Panel A</t.Content>
          <div data-case="modifier" {{t.content value="b"}}>Panel B</div>
        </Tabs>
      </template>,
    )
    const tabs = new TabsView()
    const [componentList, modifierList] = tabs.parts('list')
    // the same list classes
    await the(rendering(modifierList!).classes).should.eql(rendering(componentList!).classes)
    const listAttributes = (element: Element) => {
      const { attributes } = rendering(element)
      delete attributes['aria-label']
      return attributes
    }
    await the(listAttributes(modifierList!)).should.eql(listAttributes(componentList!))
    await the(rendering(tabs.trigger('b')).classes).should.eql(rendering(tabs.trigger('a')).classes)
    const triggerAttributes = (value: string) => {
      const { attributes } = rendering(tabs.trigger(value))
      delete attributes['aria-selected']
      delete attributes['data-state']
      return attributes
    }
    await the(triggerAttributes('b')).should.eql(triggerAttributes('a'))
    await the(rendering(tabs.content('b')).classes).should.eql(rendering(tabs.content('a')).classes)
    // tabsListClasses() is what the list renders
    await the(tabsListClasses({ variant: 'line' }).split(' ').sort()).should.eql(
      rendering(componentList!).classes,
    )
    await the(tabsListAttributes({ variant: 'line' })).should.eql({
      'data-slot': 'tabs-list',
      'data-variant': 'line',
    })
    await a11yAudit()
  })

  test('link tabs look like the others', async function () {
    const stay = (event: Event) => event.preventDefault()
    document.addEventListener('click', stay)
    try {
      await render(
        <template>
          <Tabs @defaultValue="overview" as |t|>
            <t.List aria-label="Pages">
              <t.Trigger @as="a" @value="overview" href="#overview">Overview</t.Trigger>
              <t.Trigger @as="a" @value="reports" href="#reports">Reports</t.Trigger>
            </t.List>
          </Tabs>
        </template>,
      )
      const tabs = new TabsView()
      await tabs.read('isLink', 'overview').should.be.true()
      await tabs.classesOf(tabs.trigger('overview')).should.include('jn-tabs-trigger')
      await tabs.attributeOf(tabs.trigger('overview'), 'type').should.be.null()
      const style = getComputedStyle(tabs.trigger('overview'))
      // inline-flex, in the flex list
      await the(style.display).should.equal('flex')
      await the(style.textDecorationLine).should.equal('none')
      await the(style.height).should.equal('25px')
      await tabs.select('reports')
      await tabs.read('selected').should.equal('reports')
      await a11yAudit()
    } finally {
      document.removeEventListener('click', stay)
    }
  })

  test('RTL: the tabs run right to left, and the left arrow moves forward', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Tabs @defaultValue="overview" as |t|>
            <t.List aria-label="لوحة التحكم">
              <t.Trigger @value="overview">نظرة عامة</t.Trigger>
              <t.Trigger @value="analytics">التحليلات</t.Trigger>
            </t.List>
          </Tabs>
        </DirectionProvider>
      </template>,
    )
    const tabs = new TabsView()
    const [overview, analytics] = tabs.triggers
    // the first tab is on the right
    await the(
      Boolean(
        px(String(overview!.getBoundingClientRect().left)) >
        px(String(analytics!.getBoundingClientRect().left)),
      ),
    ).should.be.true()
    await tab()
    await tabs.read('focused').should.equal('overview')
    await tabs.press('ArrowLeft')
    await tabs.read('selected').should.equal('analytics')
    await a11yAudit()
  })
})
