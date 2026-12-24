import { module, test } from 'qunit'
import type { TOC } from '@ember/component/template-only'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NavigationMenu, navigationMenuTriggerStyle } from '@ember-joinery/ember'
import { NavigationMenuHarness, pressKey, tab, the } from '@ember-joinery/test-support'
import { Nav } from 'test-app/tests/helpers/harnesses/components/navigation-menu'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

const rect = (element: Element) => element.getBoundingClientRect()

/** The colour a token resolves to, as computed styles report colours. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.body.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

/** Ends the running animations, so computed styles are the resting ones. */
function finishAnimations(element: Element) {
  for (const animation of element.getAnimations({ subtree: true })) animation.finish()
}

/** Upstream's demo, cut down: two triggers with contents of their own width, and a link. */
const Demo: TOC<{ Args: { viewport?: boolean; indicator?: boolean } }> = <template>
  <NavigationMenu @viewport={{@viewport}} @name="site" as |n|>
    <n.List>
      <n.Item @value="start" as |item|>
        <item.Trigger>Getting started</item.Trigger>
        <item.Content>
          <ul style="width: 384px; margin: 0; padding: 0; list-style: none">
            <li><n.Link href="#intro">Introduction</n.Link></li>
            <li><n.Link href="#install">Installation</n.Link></li>
          </ul>
        </item.Content>
      </n.Item>
      <n.Item @value="components" as |item|>
        <item.Trigger>Components</item.Trigger>
        <item.Content>
          <ul style="width: 500px; margin: 0; padding: 0; list-style: none">
            <li><n.Link href="#alert">Alert Dialog</n.Link></li>
          </ul>
        </item.Content>
      </n.Item>
      <n.Item>
        <n.Link href="#docs" class={{(navigationMenuTriggerStyle)}}>Docs</n.Link>
      </n.Item>
    </n.List>
    {{#if @indicator}}
      <n.Indicator />
    {{/if}}
  </NavigationMenu>
</template>

/**
 * An element's classes, in order, to compare two elements' as sets. Before 7.1, Ember gives a
 * part rendered through `As` `ember-view` too; rendering() leaves that out.
 */
const classes = (element: Element) => rendering(element).classes

module('Integration | components | navigation-menu', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream’s classes and slots, with a viewport', async function () {
    await render(<template><Demo /></template>)
    const nav = new Nav('site')
    await nav.classesOf().should.include('jn-navigation-menu')
    await nav.classesOf().should.include('group/navigation-menu')
    await nav.attributeOf('element', 'data-slot').should.equal('navigation-menu')
    await nav.attributeOf('element', 'data-viewport').should.equal('true')
    await nav.classesOf('list').should.include('jn-navigation-menu-list')
    await nav.classesOf('list').should.include('group')
    await nav.attributeOf('list', 'data-slot').should.equal('navigation-menu-list')
    await nav.read('itemCount').should.equal(3)
    await nav.classesOf('firstItem').should.include('jn-navigation-menu-item')
    const start = nav.item('Getting started')
    await nav.classesOf(start.trigger).should.include('jn-navigation-menu-trigger')
    await nav.classesOf(start.trigger).should.include('group/navigation-menu-trigger')
    await nav.classesOf(start.trigger).should.include('group')
    await nav.attributeOf(start.trigger, 'data-slot').should.equal('navigation-menu-trigger')
    await nav.attributeOf(nav.triggerIconOf('Getting started'), 'aria-hidden').should.equal('true')
    const docs = nav.listLink('Docs')
    await nav.classesOf(docs).should.include('jn-navigation-menu-link')
    // navigationMenuTriggerStyle() gives a link the look
    await nav.classesOf(docs).should.include('jn-navigation-menu-trigger')
    await nav.attributeOf(docs, 'data-slot').should.equal('navigation-menu-link')
    // always there
    await nav.locate('viewportWrapper').should.not.be.absent()
    await a11yAudit()

    await start.open()
    await nav.classesOf('viewport').should.include('jn-navigation-menu-viewport')
    await nav.attributeOf('viewport', 'data-slot').should.equal('navigation-menu-viewport')
    await nav.attributeOf('viewport', 'data-state').should.equal('open')
    // in its wrapper
    await the(nav.viewport!.parentElement!.className).should.equal(
      'jn-navigation-menu-viewport-wrapper',
    )
    await nav.classesOf(start.content).should.include('jn-navigation-menu-content')
    await nav.attributeOf(start.content, 'data-slot').should.equal('navigation-menu-content')
    await nav.classesOf(start.link('Introduction')).should.include('jn-navigation-menu-link')
    await a11yAudit()
  })

  test('its style sheet sizes and places it, without Tailwind', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 100px; width: 1000px">
          <Demo />
        </div>
      </template>,
    )
    const nav = new Nav()
    await nav.styleOf('element', 'display').should.equal('flex')
    await nav.styleOf('element', 'position').should.equal('relative')
    await nav.styleOf('element', 'justify-content').should.equal('center')
    await nav.styleOf('list', 'display').should.equal('flex')
    await nav.styleOf('list', 'list-style-type').should.equal('none')

    const start = nav.item('Getting started')
    const trigger = start.trigger
    await nav.styleOf(trigger, 'display').should.equal('inline-flex')
    // h-9
    await nav.styleOf(trigger, 'height').should.equal('36px')
    // px-2.5
    await nav.styleOf(trigger, 'padding-inline-start').should.equal('10px')
    // py-1.5
    await nav.styleOf(trigger, 'padding-top').should.equal('6px')
    // rounded-lg
    await nav.styleOf(trigger, 'border-top-left-radius').should.equal('10px')
    // text-sm
    await the(px(await nav.styleOf(trigger, 'font-size'))).should.equal(14)
    // font-medium
    await nav.styleOf(trigger, 'font-weight').should.equal('500')
    const docs = nav.listLink('Docs')
    // a link with navigationMenuTriggerStyle() takes the trigger’s px-2.5, as tailwind-merge gives it upstream
    await nav.styleOf(docs, 'padding-inline-start').should.equal('10px')
    // and its py-1.5, over the link’s p-2
    await nav.styleOf(docs, 'padding-top').should.equal('6px')
    // h-9
    await nav.styleOf(docs, 'height').should.equal('36px')
    // font-medium
    await nav.styleOf(docs, 'font-weight').should.equal('500')
    const icon = nav.chevronOf('Getting started')
    // its chevron is size-3
    await nav.styleOf(icon, 'width').should.equal('12px')
    // ms-1
    await nav.styleOf(icon, 'margin-inline-start').should.equal('4px')

    await start.open()
    const viewport = nav.viewport!
    finishAnimations(nav.element)
    const content = start.content!
    // bg-popover
    await nav.styleOf(viewport, 'background-color').should.equal(token('--popover'))
    // rounded-lg
    await nav.styleOf(viewport, 'border-top-left-radius').should.equal('10px')
    // shadow and its ring
    await nav.styleOf(viewport, 'box-shadow').should.not.equal('none')
    await nav.styleOf(viewport, 'overflow').should.equal('hidden')
    // mt-1.5
    await nav.styleOf(viewport, 'margin-top').should.equal('6px')
    // The test container is drawn at half size, so these compare layout sizes, not rects.
    // as wide as the content
    await the(viewport.offsetWidth).should.equal(content.offsetWidth)
    // and as tall
    await the(viewport.offsetHeight).should.equal(content.offsetHeight)
    // the content’s own width, and its p-1
    await the(content.offsetWidth).should.equal(384 + 8)
    const wrapper = viewport.parentElement!
    // below the menu (top-full)
    await the(wrapper.offsetTop).should.equal(nav.element.offsetHeight)
    // mt-1.5
    await the(viewport.offsetTop).should.equal(6)
    // md:absolute
    await nav.styleOf(content, 'position').should.equal('absolute')
    // the open trigger is tinted (data-open:bg-muted/50)
    await nav.styleOf(start.trigger, 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // the chevron turns while it is open
    await nav.styleOf(icon, 'rotate').should.equal('180deg')
    const link = start.link('Introduction')
    // p-2
    await nav.styleOf(link, 'padding-top').should.equal('8px')
    // rounded-md, in a content
    await nav.styleOf(link, 'border-top-left-radius').should.equal('8px')
    await a11yAudit()

    await nav.item('Components').open()
    finishAnimations(nav.element)
    // the viewport takes the new content’s width
    await the(viewport.offsetWidth).should.equal(500 + 8)
    await a11yAudit()
  })

  test('the keyboard: Tab into the open content and on, Escape back to the trigger', async function () {
    await render(<template><Demo /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.openWithKeyboard()
    await the(start.isOpen).should.be.true()
    await tab()
    await nav.read('focused').should.equal('Introduction')
    await pressKey('ArrowDown')
    await nav.read('focused').should.equal('Installation')
    await nav.pressEscape()
    await the(start.isOpen).should.be.false()
    await nav.isFocusedAt(start.trigger).should.be.true()
    await pressKey('ArrowRight')
    await nav.read('focused').should.equal('Components')
    await a11yAudit()
  })

  test('without a viewport, each content is a panel of its own below its trigger', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 100px; width: 1000px">
          <Demo @viewport={{false}} />
        </div>
      </template>,
    )
    const nav = new Nav()
    await nav.attributeOf('element', 'data-viewport').should.equal('false')
    await nav.locate('viewportWrapper').should.be.absent()
    const start = nav.item('Getting started')
    await start.open()
    const content = start.content!
    finishAnimations(content)
    // in its item
    await the(start.trigger.closest('li')!.contains(content)).should.be.true()
    // bg-popover
    await nav.styleOf(content, 'background-color').should.equal(token('--popover'))
    // rounded-lg
    await nav.styleOf(content, 'border-top-left-radius').should.equal('10px')
    // mt-1.5
    await nav.styleOf(content, 'margin-top').should.equal('6px')
    // below its trigger (top-full), 6px off
    await the(content.offsetTop).should.equal(start.trigger.offsetHeight + 6)
    await a11yAudit()
  })

  test('the trigger and link modifiers render what Trigger and Link do', async function () {
    await render(
      <template>
        <NavigationMenu as |n|>
          <n.List>
            <n.Item @value="mine" as |item|>
              <button type="button" {{item.trigger}}>Mine</button>
              <item.Content>
                <a href="#own" {{n.link}}>Own link</a>
                <n.Link href="#theirs">Their link</n.Link>
              </item.Content>
            </n.Item>
            <n.Item @value="start" as |item|>
              <item.Trigger>Getting started</item.Trigger>
              <item.Content><n.Link href="#intro">Introduction</n.Link></item.Content>
            </n.Item>
          </n.List>
        </NavigationMenu>
      </template>,
    )
    const nav = new NavigationMenuHarness()
    const mine = nav.item('Mine')
    const trigger = nav.trigger('Getting started')
    // the Trigger’s classes
    await the(classes(mine.trigger)).should.eql(classes(trigger))
    await nav.attributeOf(mine.trigger, 'data-slot').should.equal('navigation-menu-trigger')
    // styled as one: h-9
    await nav.styleOf(mine.trigger, 'height').should.equal('36px')
    // px-2.5
    await nav.styleOf(mine.trigger, 'padding-inline-start').should.equal('10px')
    await a11yAudit()

    await mine.openWithKeyboard()
    await settled()
    const link = mine.link('Own link')
    // the Link’s classes
    await the(classes(link)).should.eql(classes(mine.link('Their link')))
    await nav.attributeOf(link, 'data-slot').should.equal('navigation-menu-link')
    // styled as one: p-2
    await nav.styleOf(link, 'padding-top').should.equal('8px')
    await tab()
    // Tab goes from your trigger into its content
    await nav.read('focused').should.equal('Own link')
    await a11yAudit()
  })

  test('the indicator: a small arrow under the open trigger, as wide as it', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 100px; width: 1000px">
          <Demo @indicator={{true}} />
        </div>
      </template>,
    )
    const nav = new Nav()
    // not rendered while nothing is open
    await nav.read('indicator').should.be.null()
    const start = nav.item('Getting started')
    await start.open()
    finishAnimations(nav.element)
    const indicator = nav.indicator!
    await nav.classesOf(indicator).should.include('jn-navigation-menu-indicator')
    await nav.attributeOf(indicator, 'data-slot').should.equal('navigation-menu-indicator')
    await nav.attributeOf(indicator, 'data-state').should.equal('visible')
    await nav.attributeOf(indicator, 'aria-hidden').should.equal('true')
    // in the list’s track
    await the(indicator.parentElement).should.equal(nav.list.parentElement)
    await nav.styleOf(indicator, 'display').should.equal('flex')
    // h-1.5
    await nav.styleOf(indicator, 'height').should.equal('6px')
    await nav.styleOf(indicator, 'overflow').should.equal('hidden')
    // items-end
    await the(flexAlignment(await nav.styleOf(indicator, 'align-items'))).should.equal('flex-end')
    // top-full
    await the(indicator.offsetTop).should.equal(nav.list.parentElement!.offsetHeight)
    // as wide as the trigger
    await the(indicator.offsetWidth).should.equal(start.trigger.offsetWidth)
    const arrow = nav.indicatorArrow
    // w-2
    await nav.styleOf(arrow, 'width').should.equal('8px')
    // h-2
    await nav.styleOf(arrow, 'height').should.equal('8px')
    // rotate-45
    await nav.styleOf(arrow, 'rotate').should.equal('45deg')
    // bg-border
    await nav.styleOf(arrow, 'background-color').should.equal(token('--border'))
    await a11yAudit()

    const components = nav.item('Components')
    await components.open()
    // moved along to the open trigger
    await the(indicator.style.transform).should.equal(
      `translateX(${components.trigger.offsetLeft}px)`,
    )
    await a11yAudit()
  })

  test('@as renders a part as another element, styled the same', async function () {
    await render(
      <template>
        <NavigationMenu @as="div" role="navigation" aria-label="Site" as |n|>
          <n.List>
            <n.Item @value="start" as |item|>
              <item.Trigger @as="span" role="button" tabindex="0">Getting started</item.Trigger>
              <item.Content @as="section">
                <n.Link @as="button" type="button">Introduction</n.Link>
              </item.Content>
            </n.Item>
          </n.List>
        </NavigationMenu>
      </template>,
    )
    const nav = new NavigationMenuHarness()
    await nav.tagNameOf().should.equal('div')
    await nav.classesOf().should.include('jn-navigation-menu')
    const start = nav.item('Getting started')
    await nav.tagNameOf(start.trigger).should.equal('span')
    await nav.classesOf(start.trigger).should.include('jn-navigation-menu-trigger')
    await nav.attributeOf(start.trigger, 'data-slot').should.equal('navigation-menu-trigger')
    await nav.attributeOf(start.trigger, 'aria-expanded').should.equal('false')
    // h-9
    await nav.styleOf(start.trigger, 'height').should.equal('36px')
    await a11yAudit()

    await start.open()
    await nav.tagNameOf(start.content).should.equal('section')
    await nav.classesOf(start.content).should.include('jn-navigation-menu-content')
    await nav.attributeOf(start.content, 'data-slot').should.equal('navigation-menu-content')
    const link = start.link('Introduction')
    await nav.tagNameOf(link).should.equal('button')
    await nav.classesOf(link).should.include('jn-navigation-menu-link')
    await nav.attributeOf(link, 'data-slot').should.equal('navigation-menu-link')
    await a11yAudit()
  })

  test('with @viewport={{false}}, n.Viewport places the viewport yourself', async function () {
    await render(
      <template>
        <NavigationMenu @viewport={{false}} as |n|>
          <n.List>
            <n.Item @value="start" as |item|>
              <item.Trigger>Getting started</item.Trigger>
              <item.Content><n.Link href="#intro">Introduction</n.Link></item.Content>
            </n.Item>
          </n.List>
          <n.Viewport />
        </NavigationMenu>
      </template>,
    )
    const nav = new Nav()
    await nav.read('viewportWrapperCount').should.equal(1)
    const start = nav.item('Getting started')
    await start.open()
    await nav.classesOf('viewport').should.include('jn-navigation-menu-viewport')
    await nav.attributeOf('viewport', 'data-slot').should.equal('navigation-menu-viewport')
    // the content shows in it
    await the(nav.viewport!.contains(start.content)).should.be.true()
    await a11yAudit()
  })

  test('right to left, the viewport starts at the right', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 100px; width: 1000px">
          <DirectionProvider @dir="rtl"><Demo /></DirectionProvider>
        </div>
      </template>,
    )
    const nav = new Nav()
    await nav.item('Getting started').open()
    finishAnimations(nav.element)
    const wrapper = nav.viewport!.parentElement!
    // start-0 is the right edge
    await the(Math.abs(rect(wrapper).right - rect(nav.element).right)).should.not.be.above(1)
    const icon = nav.chevronOf('Getting started')!
    await nav.styleOf(icon, 'margin-inline-start').should.equal('4px')
    // the chevron after the text, on the left
    await the(rect(icon).left).should.be.below(rect(nav.trigger('Getting started')).left + 20)
    await a11yAudit()
  })
})
