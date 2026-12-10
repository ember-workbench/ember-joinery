import { module, test } from 'qunit'
import type { TOC } from '@ember/component/template-only'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NavigationMenu } from '@ember-joinery/primitives/navigation-menu'
import {
  NavigationMenuHarness,
  hover,
  press,
  pressKey,
  tab,
  the,
  unhover,
} from '@ember-joinery/test-support'
import { Nav } from 'test-app/tests/helpers/harnesses/primitives/navigation-menu'

/** Fixed sizes, so the viewport's size and the indicator's place can be checked. */
const Styles = <template>
  <style>
    .nm-root {
      position: relative;
    }
    .nm-list {
      display: flex;
      margin: 0;
      padding: 0;
      list-style: none;
    }
    .nm-trigger,
    .nm-list > li > a {
      display: block;
      width: 100px;
      height: 30px;
      padding: 0;
      border: 0;
    }
    .nm-content {
      position: absolute;
      top: 0;
      left: 0;
    }
    .nm-content a {
      display: block;
      height: 20px;
    }
    .nm-viewport {
      position: relative;
      width: var(--radix-navigation-menu-viewport-width);
      height: var(--radix-navigation-menu-viewport-height);
    }
  </style>
</template>

class State {
  @tracked value = ''
  changes: string[] = []
  selected: string[] = []
  setValue = (value: string) => {
    this.changes.push(value)
    this.value = value
  }
  select = (name: string) => () => this.selected.push(name)
  keepOpen = (event: Event) => event.preventDefault()
}

/** Two items with contents (one 200 wide, one 300), a plain link, a viewport and an indicator. */
const Menu: TOC<{ Args: { state: State } }> = <template>
  <Styles />
  <NavigationMenu
    class="nm-root"
    @value={{@state.value}}
    @onValueChange={{@state.setValue}}
    @name="site"
    as |n|
  >
    <n.List class="nm-list">
      <n.Item @value="start" as |item|>
        <item.Trigger class="nm-trigger">Getting started</item.Trigger>
        <item.Content class="nm-content" style="width: 200px">
          <n.Link href="#intro" @onSelect={{@state.select "intro"}}>Introduction</n.Link>
          <n.Link href="#install">Installation</n.Link>
        </item.Content>
      </n.Item>
      <n.Item @value="components" as |item|>
        <item.Trigger class="nm-trigger">Components</item.Trigger>
        <item.Content class="nm-content" style="width: 300px">
          <n.Link href="#alert" @onSelect={{@state.keepOpen}}>Alert Dialog</n.Link>
          <n.Link href="#tabs">Tabs</n.Link>
        </item.Content>
      </n.Item>
      <n.Item>
        <n.Link href="#docs" @active={{true}}>Docs</n.Link>
      </n.Item>
    </n.List>
    <n.Indicator class="nm-indicator" />
    <n.Viewport class="nm-viewport" />
  </NavigationMenu>
</template>

module('Integration | primitives | navigation-menu', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a nav, its list and items, and triggers that control their contents', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new Nav('site')
    await nav.tagNameOf().should.equal('nav')
    await nav.attributeOf('element', 'aria-label').should.equal('Main')
    await nav.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await nav.tagNameOf('list').should.equal('ul')
    await nav.attributeOf('list', 'data-orientation').should.equal('horizontal')
    // in the indicator’s track
    await the(nav.list.parentElement!.style.position).should.equal('relative')
    await nav.read('listItemCount').should.equal(3)
    await nav.read('triggerLabels').should.eql(['Getting started', 'Components'])
    await nav.read('listLinks').should.eql(['Docs'])
    const start = nav.item('Getting started')
    await nav.tagNameOf(start.trigger).should.equal('button')
    await nav.attributeOf(start.trigger, 'aria-expanded').should.equal('false')
    await nav.attributeOf(start.trigger, 'data-state').should.equal('closed')
    await nav
      .attributeOf(start.trigger, 'aria-controls')
      .should.equal(`${nav.element.id}-content-start`)
    await nav.attributeOf(start.trigger, 'id').should.equal(`${nav.element.id}-trigger-start`)
    // its content isn’t rendered while closed
    await the(start.content).should.be.null()
    // nor is the viewport
    await nav.read('viewport').should.be.null()
    await nav.attributeOf(nav.listLink('Docs'), 'aria-current').should.equal('page')
    await nav.attributeOf(nav.listLink('Docs'), 'data-active').should.equal('')
    await a11yAudit()
  })

  test('a click opens a content in the viewport, sized to it; another click closes it', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new Nav()
    const start = nav.item('Getting started')
    await start.toggle()
    await the(start.isOpen).should.be.true()
    await the(state.value).should.equal('start')
    await nav.attributeOf(start.trigger, 'data-state').should.equal('open')
    const viewport = nav.viewport!
    await nav.attributeOf(viewport, 'data-state').should.equal('open')
    // the content shows in the viewport
    await the(Boolean(viewport.contains(start.content))).should.be.true()
    await nav.attributeOf(start.content, 'aria-labelledby').should.equal(start.trigger.id)
    // as Radix’s, in a viewport
    await nav.attributeOf(start.content, 'data-state').should.be.null()
    // opening from closed: no motion
    await nav.attributeOf(start.content, 'data-motion').should.be.null()
    await the(start.links).should.eql(['Introduction', 'Installation'])
    await nav.read('viewportSize').should.eql({ width: 200, height: 40 })
    await the(start.label).should.equal('Getting started')
    // the content is owned after its trigger, for assistive technology
    await nav.locate(nav.ownerOf(start.content!.id)).should.not.be.absent()
    await a11yAudit()

    await start.toggle()
    await the(start.isOpen).should.be.false()
    await nav.read('viewport').should.be.null()
    await the(state.changes).should.eql(['start', ''])
    await a11yAudit()
  })

  test('switching contents: each slides from the side of the trigger it replaces', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    const components = nav.item('Components')
    await start.open()
    await components.open()
    // from the end: its trigger is after
    await the(components.motion).should.equal('from-end')
    // resized to the new content
    await nav.read('viewportSize').should.eql({ width: 300, height: 40 })
    await start.open()
    await the(start.motion).should.equal('from-start')
    await a11yAudit()
  })

  test('the pointer opens a content after a delay, at once while another was just open, and closes it on leaving', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    const components = nav.item('Components')
    const begun = performance.now()
    await start.hover()
    await the(start.isOpen).should.be.true()
    // after the 200ms delay
    await the(performance.now() - begun >= 190).should.be.true()
    await unhover(start.trigger, { side: 'right' })
    const moved = performance.now()
    await hover(components.trigger)
    // moving to another trigger opens it
    await the(components.isOpen).should.be.true()
    // at once, as one had just been open
    await the(performance.now() - moved < 150).should.be.true()
    await unhover(components.trigger, { side: 'top' })
    // leaving both closes it
    await nav.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a value its parent refuses doesn’t skip the next open’s delay', async function () {
    const state = new State()
    // A parent that never lets "components" open.
    state.setValue = (value: string) => {
      state.changes.push(value)
      if (value !== 'components') state.value = value
    }
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    const components = nav.item('Components')
    await press(components.trigger)
    await the(state.changes).should.eql(['components'])
    // its parent kept it closed
    await nav.read('isOpen').should.be.false()
    const begun = performance.now()
    await start.hover()
    await the(start.isOpen).should.be.true()
    // nothing opened, so it waits for the delay
    await the(performance.now() - begun >= 190).should.be.true()
    await a11yAudit()
  })

  test('the pointer on the viewport keeps the content open', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.hover()
    // Off the trigger and straight onto the viewport, before the close delay is up.
    const mouse = { pointerType: 'mouse', bubbles: false }
    start.trigger.dispatchEvent(new PointerEvent('pointerleave', mouse))
    nav.viewport!.dispatchEvent(new PointerEvent('pointerenter', mouse))
    await settled()
    // the pointer is on its way into it
    await the(start.isOpen).should.be.true()
    await unhover(nav.viewport!, { side: 'bottom' })
    await the(start.isOpen).should.be.false()
    await a11yAudit()
  })

  test('a link closes the content it is in, unless its @onSelect prevents it', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.open()
    await start.select('Introduction')
    await the(state.selected).should.eql(['intro'])
    await the(start.isOpen).should.be.false()
    const components = nav.item('Components')
    await components.open()
    await components.select('Alert Dialog')
    // prevented
    await the(components.isOpen).should.be.true()
    await a11yAudit()
  })

  test('Tab goes from an open trigger into its content, and out to the next trigger', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.openWithKeyboard()
    // Enter opens it
    await the(start.isOpen).should.be.true()
    // focus stays on the trigger
    await nav.isFocusedAt(start.trigger).should.be.true()
    await tab()
    // Tab goes into the content
    await nav.read('focused').should.equal('Introduction')
    await tab()
    await nav.read('focused').should.equal('Installation')
    await tab()
    // and out to the next trigger
    await nav.read('focused').should.equal('Components')
    await the(start.isOpen).should.be.true()
    await tab({ shift: true })
    // Shift+Tab goes back into the content, at its end
    await nav.read('focused').should.equal('Installation')
    await a11yAudit()
  })

  test('a trigger of your own, with the modifier, has the focus proxy and aria-owns too', async function () {
    await render(
      <template>
        <Styles />
        <NavigationMenu class="nm-root" as |n|>
          <n.List class="nm-list">
            <n.Item @value="start" as |item|>
              <button type="button" class="nm-trigger" {{item.trigger}}>Getting started</button>
              <item.Content class="nm-content">
                <n.Link href="#intro">Introduction</n.Link>
                <n.Link href="#install">Installation</n.Link>
              </item.Content>
            </n.Item>
            <n.Item @value="components" as |item|>
              <item.Trigger class="nm-trigger">Components</item.Trigger>
              <item.Content class="nm-content"><n.Link href="#tabs">Tabs</n.Link></item.Content>
            </n.Item>
          </n.List>
          <n.Viewport class="nm-viewport" />
        </NavigationMenu>
      </template>,
    )
    const nav = new Nav()
    const start = nav.item('Getting started')
    await start.openWithKeyboard()
    await settled()
    await the(start.isOpen).should.be.true()
    // the item renders the proxy, after the trigger
    await nav.read('focusProxyCount', 'Getting started').should.equal(1)
    // and owns the content after it, for assistive technology
    await nav.locate(nav.ownerOf(start.content!.id, 'Getting started')).should.not.be.absent()
    await tab()
    // Tab goes into the content
    await nav.read('focused').should.equal('Introduction')
    await tab()
    await tab()
    // and out to the next trigger
    await nav.read('focused').should.equal('Components')
    await tab({ shift: true })
    // Shift+Tab goes back in, at its end
    await nav.read('focused').should.equal('Installation')
    await a11yAudit()

    await nav.item('Components').open()
    // only the open trigger’s, which its Trigger renders
    await nav.read('focusProxyCount').should.equal(1)
    // right after it
    await the(
      nav.trigger('Components').nextElementSibling?.getAttribute('data-test-jn-part'),
    ).should.equal('focus-proxy')
    await a11yAudit()
  })

  test('without a viewport, Tab goes through a modifier trigger’s content and on', async function () {
    await render(
      <template>
        <Styles />
        <NavigationMenu as |n|>
          <n.List class="nm-list">
            <n.Item as |item|>
              <button type="button" class="nm-trigger" {{item.trigger}}>Learn</button>
              <item.Content class="nm-content">
                <n.Link href="#a">A</n.Link>
                <n.Link href="#b">B</n.Link>
              </item.Content>
            </n.Item>
            <n.Item><n.Link href="#docs">Docs</n.Link></n.Item>
          </n.List>
        </NavigationMenu>
      </template>,
    )
    const nav = new Nav()
    const learn = nav.item('Learn')
    for (let round = 0; round < 2; round++) {
      await learn.openWithKeyboard()
      await settled()
      // nothing to re-parent
      await nav.locate('anyOwner').should.be.absent()
      await tab()
      // each time: Tab goes into the content
      await nav.read('focused').should.equal('A')
      await tab()
      await tab()
      // and on past it
      await nav.read('focused').should.equal('Docs')
      await tab({ shift: true })
      // Shift+Tab goes back in, at its end
      await nav.read('focused').should.equal('B')
      await nav.pressEscape()
      await the(learn.isOpen).should.be.false()
    }
    await a11yAudit()
  })

  test('ArrowDown on an open trigger enters its content; the arrows move between triggers and links', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await nav.locate(start.trigger).focus()
    await pressKey('ArrowRight')
    await nav.read('focused').should.equal('Components')
    await pressKey('ArrowRight')
    await nav.read('focused').should.equal('Docs')
    await pressKey('ArrowRight')
    // not round
    await nav.read('focused').should.equal('Docs')
    await pressKey('Home')
    await nav.read('focused').should.equal('Getting started')
    await pressKey('End')
    await nav.read('focused').should.equal('Docs')
    await pressKey('ArrowLeft')
    await nav.read('focused').should.equal('Components')
    await nav.item('Components').openWithKeyboard()
    await pressKey('ArrowDown')
    // ArrowDown enters the open content
    await nav.read('focused').should.equal('Alert Dialog')
    await pressKey('ArrowDown')
    // and moves between its links
    await nav.read('focused').should.equal('Tabs')
    await pressKey('ArrowUp')
    await nav.read('focused').should.equal('Alert Dialog')
    await a11yAudit()
  })

  test('Escape closes the content, focus back on its trigger; the pointer then waits to leave', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.openWithKeyboard()
    await pressKey('ArrowDown')
    await nav.read('focused').should.equal('Introduction')
    await nav.pressEscape()
    await the(start.isOpen).should.be.false()
    await nav.isFocusedAt(start.trigger).should.be.true()
    // The pointer, resting on the trigger all along, moves a little.
    start.trigger.dispatchEvent(
      new PointerEvent('pointermove', { pointerType: 'mouse', bubbles: true }),
    )
    await settled()
    // it doesn’t open it again until the pointer has left
    await the(start.isOpen).should.be.false()
    await hover(start.trigger)
    // coming back onto the trigger does
    await the(start.isOpen).should.be.true()
    await a11yAudit()
  })

  test('a press outside closes it; a press on a trigger or in the viewport doesn’t', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.open()
    await press(nav.viewport!)
    // not in the viewport
    await the(start.isOpen).should.be.true()
    await press(nav.trigger('Components'))
    // a trigger opens its own
    await nav.read('openItem').should.equal('Components')
    await nav.pressOutside()
    await nav.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the indicator goes under the open trigger, as wide as it', async function () {
    const state = new State()
    await render(<template><Menu @state={{state}} /></template>)
    const nav = new NavigationMenuHarness()
    // not while nothing is open
    await nav.read('indicator').should.be.null()
    await nav.item('Components').open()
    const indicator = nav.indicator!
    await nav.attributeOf(indicator, 'data-state').should.equal('visible')
    await nav.attributeOf(indicator, 'aria-hidden').should.equal('true')
    // in the list’s track
    await the(indicator.parentElement).should.equal(nav.list.parentElement)
    await the(indicator.style.width).should.equal('100px')
    await the(indicator.style.transform).should.equal('translateX(100px)')
    await nav.item('Getting started').open()
    await the(indicator.style.transform).should.equal('translateX(0px)')
    await a11yAudit()
  })

  test('without a viewport, a content shows in its item, with data-state', async function () {
    await render(
      <template>
        <Styles />
        <NavigationMenu as |n|>
          <n.List class="nm-list">
            <n.Item as |item|>
              <item.Trigger class="nm-trigger">Learn</item.Trigger>
              <item.Content class="nm-content"><n.Link href="#a">A</n.Link></item.Content>
            </n.Item>
          </n.List>
        </NavigationMenu>
      </template>,
    )
    const nav = new Nav()
    const learn = nav.item('Learn')
    await learn.open()
    // in its item
    await the(learn.trigger.closest('li')!.contains(learn.content)).should.be.true()
    await nav.attributeOf(learn.content, 'data-state').should.equal('open')
    // nothing to re-parent
    await nav.locate('anyOwner').should.be.absent()
    await a11yAudit()
  })

  test('uncontrolled, with @defaultValue; a link of your own with the link modifier', async function () {
    await render(
      <template>
        <Styles />
        <NavigationMenu @defaultValue="learn" as |n|>
          <n.List class="nm-list">
            <n.Item @value="learn" as |item|>
              <item.Trigger class="nm-trigger">Learn</item.Trigger>
              <item.Content class="nm-content">
                <a href="#mine" {{n.link}}>Mine</a>
              </item.Content>
            </n.Item>
          </n.List>
          <n.Viewport class="nm-viewport" />
        </NavigationMenu>
      </template>,
    )
    const nav = new NavigationMenuHarness()
    const learn = nav.item('Learn')
    await the(learn.isOpen).should.be.true()
    await the(learn.links).should.eql(['Mine'])
    await learn.select('Mine')
    await the(learn.isOpen).should.be.false()
    await a11yAudit()
  })

  test('vertical: ArrowRight on an open trigger enters its content, and the indicator moves down', async function () {
    await render(
      <template>
        <Styles />
        <NavigationMenu @orientation="vertical" @defaultValue="b" as |n|>
          <n.List class="nm-list" style="flex-direction: column">
            <n.Item @value="a" as |item|>
              <item.Trigger class="nm-trigger">A</item.Trigger>
              <item.Content class="nm-content"><n.Link href="#a">Link A</n.Link></item.Content>
            </n.Item>
            <n.Item @value="b" as |item|>
              <item.Trigger class="nm-trigger">B</item.Trigger>
              <item.Content class="nm-content"><n.Link href="#b">Link B</n.Link></item.Content>
            </n.Item>
          </n.List>
          <n.Indicator />
          <n.Viewport class="nm-viewport" />
        </NavigationMenu>
      </template>,
    )
    const nav = new NavigationMenuHarness()
    await nav.attributeOf('element', 'data-orientation').should.equal('vertical')
    await nav.attributeOf('list', 'data-orientation').should.equal('vertical')
    const b = nav.item('B')
    await the(b.isOpen).should.be.true()
    await nav.attributeOf('indicator', 'data-orientation').should.equal('vertical')
    await the(nav.indicator!.style.height).should.equal('30px')
    await the(nav.indicator!.style.transform).should.equal('translateY(30px)')
    await nav.locate(nav.trigger('A')).focus()
    await pressKey('ArrowDown')
    // ArrowDown moves on to the next trigger
    await nav.read('focused').should.equal('B')
    await pressKey('ArrowRight')
    // ArrowRight enters the open content
    await nav.read('focused').should.equal('Link B')
    await a11yAudit()
  })

  test('right to left, the arrows flip and the motion follows the triggers', async function () {
    const state = new State()
    await render(
      <template>
        <DirectionProvider @dir="rtl"><Menu @state={{state}} /></DirectionProvider>
      </template>,
    )
    const nav = new NavigationMenuHarness()
    await nav.locate(nav.trigger('Getting started')).focus()
    await pressKey('ArrowLeft')
    // ArrowLeft is next
    await nav.read('focused').should.equal('Components')
    await nav.item('Getting started').open()
    await nav.item('Components').open()
    // its trigger is left of the other: from the left
    await the(nav.item('Components').motion).should.equal('from-start')
    await a11yAudit()
  })
})
