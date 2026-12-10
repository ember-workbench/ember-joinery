import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { getRootElement, render, scrollTo } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { House, Inbox, Settings } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppShell, Icon, TabBar } from '@ember-joinery/ember'
import {
  AppShellHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'
import { TabBarPage } from 'test-app/tests/helpers/harnesses/components/tab-bar'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

/** How much the test container is drawn scaled down: a rendered box is that much smaller. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return container.getBoundingClientRect().width / container.offsetWidth
}

/** The style rule for an item with visible focus, wherever the layers put it. */
function focusRule(rules: Iterable<CSSRule | CSSStyleSheet>): CSSStyleRule | undefined {
  for (const rule of rules) {
    if (
      'selectorText' in rule &&
      String(rule.selectorText).includes('.jn-tab-bar-item:focus-visible')
    ) {
      return rule as CSSStyleRule
    }
    const found = 'cssRules' in rule ? focusRule(rule.cssRules as CSSRuleList) : undefined
    if (found) return found
  }
  return undefined
}

/** A rendered length in CSS pixels. */
const px = (length: number) => Math.round((length / scale()) * 100) / 100

/** The test's two scroll containers beside the bar, `data-test-other` and `data-test-main`. */
function scrollers(): { other: HTMLElement; main: HTMLElement } {
  return { other: new FixtureHarness('other').element, main: new FixtureHarness('main').element }
}

module('Integration | components | tab-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a nav of links, with the current one marked', async function () {
    await render(
      <template>
        <TabBar @name="main" as |bar|>
          <bar.Item @href="#home" @current={{true}}>
            <Icon @icon={{House}} /><span>Home</span>
          </bar.Item>
          <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
          <bar.Item @href="#settings"><Icon @icon={{Settings}} /><span>Settings</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage('main')
    await bar.tagNameOf('element').should.equal('nav')
    await bar.attributeOf('element', 'aria-label').should.equal('Tabs')
    await bar.classesOf('element').should.include('jn-tab-bar')
    await bar.attributeOf('element', 'data-slot').should.equal('tab-bar')
    await bar.attributeOf('element', 'data-variant').should.equal('bar')
    await bar.attributeOf('element', 'data-placement').should.equal('bottom')
    await bar.attributeOf('element', 'data-minimized').should.be.null()
    await bar.attributeOf('element', 'role').should.be.null()
    await bar.read('label').should.equal('Tabs')
    await bar.read('variant').should.equal('bar')
    await bar.read('placement').should.equal('bottom')
    await bar.read('isMinimized').should.be.false()
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Settings'])
    await bar.read('current').should.equal('Home')
    await bar.read('search').should.be.null()
    await bar.read('accessory').should.be.null()

    const [home, inbox] = bar.items
    await bar.tagNameOf(home).should.equal('a')
    await bar.attributeOf(home!, 'href').should.equal('#home')
    await bar.attributeOf(home!, 'aria-current').should.equal('page')
    await bar.classesOf(home).should.include('jn-tab-bar-item')
    await bar.attributeOf(home!, 'data-slot').should.equal('tab-bar-item')
    await bar.attributeOf(inbox!, 'aria-current').should.be.null()

    const surface = bar.part('surface')
    await bar.classesOf(surface).should.include('jn-material')
    await bar.attributeOf(surface, 'data-material').should.equal('bar')
    await bar.attributeOf(surface, 'data-scroll-edge').should.equal('soft')
    await bar.attributeOf(surface, 'data-scroll-edge-side').should.equal('top')
    await bar.styleOf('element', 'position').should.equal('sticky')
    await bar.styleOf('element', 'bottom').should.equal('0px')
    await bar.styleOf(surface, 'display').should.equal('flex')
    // 3.0625rem, with no safe area
    await bar.styleOf(surface, 'height').should.equal('49px')
    // the full width
    await the(px(box(surface).width)).should.equal(px(box(bar.element).width))
    // the icon is over the label
    await bar.styleOf(home!, 'flex-direction').should.equal('column')
    await bar.styleOf(bar.labelElement(0), 'font-size').should.equal('10px')
    for (const item of bar.items) {
      // a 44px touch target
      await the(px(box(item).width) >= 44 && px(box(item).height) >= 44).should.be.true()
    }
    // the current item stands out
    await bar.styleOf(home!, 'color').should.not.equal(style(inbox!).color)
    await a11yAudit()
  })

  test('@label names it, and select() follows a link', async function (assert) {
    const clicks: string[] = []
    const stay = (event: Event) => {
      event.preventDefault()
      clicks.push((event.currentTarget as HTMLElement).getAttribute('href')!)
    }
    await render(
      <template>
        <TabBar @label="Sections" as |bar|>
          <bar.Item @href="#home" {{on "click" stay}}><Icon @icon={{House}} /><span
            >Home</span></bar.Item>
          <bar.Item @href="#inbox" {{on "click" stay}}><Icon @icon={{Inbox}} /><span
            >Inbox</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    await bar.read('label').should.equal('Sections')
    await bar.read('current').should.be.null()
    await bar.select('Inbox')
    await the(clicks).should.eql(['#inbox'])
    await assert.rejects(bar.select('Nope'), /Nope/)
    await a11yAudit()
  })

  test('an item is another tag with @as, or your own element with the modifier', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @as="button" type="button" @current={{true}}>
            <Icon @icon={{House}} /><span>Home</span>
          </bar.Item>
          <LinkTo @route="index" {{bar.item}}><Icon @icon={{Inbox}} /><span>Inbox</span></LinkTo>
          <a href="#settings" class="active" {{bar.item}}>
            <Icon @icon={{Settings}} /><span>Settings</span>
          </a>
          <a href="#more" {{bar.item current=true}}><span>More</span></a>
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Settings', 'More'])
    const [home, inbox, settings, more] = bar.items
    await bar.tagNameOf(home).should.equal('button')
    await bar.attributeOf(home!, 'aria-current').should.equal('page')
    await bar.tagNameOf(inbox).should.equal('a')
    await bar.attributeOf(inbox!, 'href').should.equal('/')
    await bar.classesOf(inbox).should.include('jn-tab-bar-item')
    await bar.attributeOf(inbox!, 'data-slot').should.equal('tab-bar-item')
    await bar.attributeOf(more!, 'aria-current').should.equal('page')
    // styled as the component is
    await bar.styleOf(inbox!, 'flex-direction').should.equal('column')
    // the `active` class is styled as the current item
    await bar.styleOf(settings!, 'color').should.equal(style(home!).color)
    // the first current item
    await bar.read('current').should.equal('Home')
    await a11yAudit()
  })

  test('@badge shows a count or a dot, and says it', async function () {
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          <bar.Item @href="#inbox" @badge={{3}}><Icon @icon={{Inbox}} /><span
            >Inbox</span></bar.Item>
          <bar.Item @href="#chat" @badge="99+" @badgeLabel="Many unread">
            <Icon @icon={{Inbox}} /><span>Chat</span>
          </bar.Item>
          <bar.Item @href="#settings" @badge={{true}}>
            <Icon @icon={{Settings}} /><span>Settings</span>
          </bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    // a badge is not the label
    await bar.read('labels').should.eql(['Home', 'Inbox', 'Chat', 'Settings'])
    await bar.read('badgeOf', 'Home').should.be.null()
    await bar.read('badgeOf', 'Inbox').should.equal('3')
    await bar.read('badgeOf', 'Chat').should.equal('99+')
    // a dot
    await bar.read('badgeOf', 'Settings').should.equal('')

    const badge = bar.badge('Inbox')!
    await bar.attributeOf(badge, 'aria-hidden').should.equal('true')
    await bar.classesOf(badge).should.include('jn-tab-bar-badge')
    await bar.styleOf(badge, 'position').should.equal('absolute')
    await bar.textOf(bar.badgeLabel('Inbox')).should.equal('3 new')
    await bar.textOf(bar.badgeLabel('Chat')).should.equal('Many unread')
    await bar.textOf(bar.badgeLabel('Settings')).should.equal('New')
    await bar.attributeOf(bar.badge('Settings')!, 'data-dot').should.not.be.null()
    // the text is visually hidden
    await bar.styleOf(bar.badgeLabel('Inbox')!, 'position').should.equal('absolute')
    await a11yAudit()
  })

  test('floating is a capsule, with the search beside it and the accessory above', async function () {
    await render(
      <template>
        <div style="height: 300px; display: flex; flex-direction: column; justify-content: end">
          <TabBar @variant="floating" as |bar|>
            <bar.Accessory>Now playing</bar.Accessory>
            <bar.Item @href="#home" @current={{true}}>
              <Icon @icon={{House}} /><span>Home</span>
            </bar.Item>
            <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            <bar.Search @href="#search" />
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarPage()
    const surface = bar.part('surface')
    const search = bar.search!
    const accessory = bar.accessory!
    await bar.read('variant').should.equal('floating')
    await bar.classesOf(surface).should.include('jn-material')
    await bar.attributeOf(surface, 'data-scroll-edge').should.be.null()
    await bar.styleOf(surface, 'height').should.equal('56px')
    // the radius is half its height
    await the(parseFloat(style(surface).borderTopLeftRadius) >= 28).should.be.true()
    // inset from the edge
    await the(box(surface).left > box(bar.element).left).should.be.true()
    // above the bottom safe area
    await bar.styleOf('element', 'padding-bottom').should.equal('8px')

    await bar.tagNameOf(search).should.equal('a')
    await bar.attributeOf(search, 'href').should.equal('#search')
    await bar.attributeOf(search, 'aria-label').should.equal('Search')
    await bar.classesOf(search).should.include('jn-tab-bar-search')
    await bar.classesOf(search).should.include('jn-material')
    await bar.locate('searchIcon').should.not.be.absent()
    // the search is not one of the items
    await bar.read('labels').should.eql(['Home', 'Inbox'])
    // the search is beside the capsule
    await the(box(search).left >= box(surface).right).should.be.true()
    // a circle as tall as the bar
    await the(px(box(search).width)).should.equal(56)
    await the(px(box(search).height)).should.equal(56)
    // and inside the bar
    await the(box(search).right <= box(bar.element).right).should.be.true()

    await bar.textOf(accessory).should.equal('Now playing')
    await bar.classesOf(accessory).should.include('jn-tab-bar-accessory')
    await bar.classesOf(accessory).should.include('jn-material')
    // the accessory is above the capsule
    await the(box(accessory).bottom <= box(surface).top).should.be.true()
    await a11yAudit()
  })

  test('the search is a button without @href, and takes a @label', async function () {
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          <bar.Search @label="Find" />
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    const search = bar.search!
    await bar.tagNameOf(search).should.equal('button')
    await bar.attributeOf(search, 'type').should.equal('button')
    await bar.attributeOf(search, 'aria-label').should.equal('Find')
    await bar.classesOf(search).should.not.include('jn-material')
    // at the inline end of the bar
    await the(box(search).left >= box(bar.items[0]!).right - 1).should.be.true()
    await the(px(box(search).width) >= 44 && px(box(search).height) >= 44).should.be.true()
    await a11yAudit()
  })

  test('@minimizeOnScroll minimizes it when its scroll container scrolls down', async function () {
    const changes: boolean[] = []
    const changed = (value: boolean) => changes.push(value)
    await render(
      <template>
        <div id="scroller" style="height: 300px; overflow-y: auto">
          <div style="height: 2000px">Long</div>
          <TabBar
            @variant="floating"
            @minimizeOnScroll={{true}}
            @onMinimizedChange={{changed}}
            as |bar|
          >
            <bar.Accessory>Now playing</bar.Accessory>
            <bar.Item @href="#home" @current={{true}}>
              <Icon @icon={{House}} /><span>Home</span>
            </bar.Item>
            <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            <bar.Search @href="#search" />
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarPage()
    const label = bar.labelElement(0)
    const wide = px(box(bar.part('surface')).width)
    await scrollTo(bar.scroller, 0, 100)
    await scrollTo(bar.scroller, 0, 104)
    // not for less than the threshold
    await bar.read('isMinimized').should.be.false()
    await scrollTo(bar.scroller, 0, 300)
    await bar.read('isMinimized').should.be.true()
    await bar.attributeOf('element', 'data-minimized').should.not.be.null()
    await the(changes).should.eql([true])
    for (const animation of bar.element.getAnimations({ subtree: true })) animation.finish()

    const surface = bar.part('surface')
    // shorter
    await bar.styleOf(surface, 'height').should.equal('44px')
    // and narrower
    await the(px(box(surface).width) < wide).should.be.true()
    // the labels hide
    await the(px(box(label).width) <= 1).should.be.true()
    // and keep their text
    await bar.read('labels').should.eql(['Home', 'Inbox'])
    // the accessory is beside the bar
    await the(box(bar.accessory!).left >= box(surface).right).should.be.true()
    // and before the search
    await the(box(bar.accessory!).right <= box(bar.search!).left).should.be.true()
    // in the same row
    await the(Math.abs(box(bar.accessory!).top - box(surface).top) <= 1).should.be.true()
    await a11yAudit()

    await scrollTo(bar.scroller, 0, 200)
    // scrolling up clears it
    await bar.read('isMinimized').should.be.false()
    await the(changes).should.eql([true, false])
  })

  test('@scrollElement names the scroll container, and the bar variant only gets shorter', async function () {
    class State {
      @tracked scroller: HTMLElement | undefined
    }
    const state = new State()
    await render(
      <template>
        <div data-test-other style="height: 100px; overflow-y: auto"><div style="height: 900px">Long
          </div></div>
        <div data-test-main style="height: 100px; overflow-y: auto"><div style="height: 900px">Long
          </div></div>
        <TabBar @minimizeOnScroll={{true}} @scrollElement={{state.scroller}} as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    const { other, main } = scrollers()
    state.scroller = main
    const wide = px(box(bar.part('surface')).width)
    await scrollTo(other, 0, 50)
    await scrollTo(other, 0, 300)
    // another scroll container does nothing
    await bar.read('isMinimized').should.be.false()
    await scrollTo(main, 0, 50)
    await scrollTo(main, 0, 300)
    await bar.read('isMinimized').should.be.true()
    for (const animation of bar.element.getAnimations({ subtree: true })) animation.finish()
    await bar.styleOf(bar.part('surface'), 'height').should.equal('44px')
    // as wide as before
    await the(px(box(bar.part('surface')).width)).should.equal(wide)
  })

  test('without @minimizeOnScroll a scroll does nothing', async function () {
    await render(
      <template>
        <div id="scroller" style="height: 300px; overflow-y: auto">
          <div style="height: 2000px">Long</div>
          <TabBar as |bar|>
            <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarPage()
    await scrollTo(bar.scroller, 0, 50)
    await scrollTo(bar.scroller, 0, 300)
    await bar.read('isMinimized').should.be.false()
  })

  test('@minimized controls it', async function () {
    class State {
      @tracked minimized = true
    }
    const state = new State()
    const asked: boolean[] = []
    const ask = (value: boolean) => asked.push(value)
    await render(
      <template>
        <div id="scroller" style="height: 300px; overflow-y: auto">
          <div style="height: 2000px">Long</div>
          <TabBar
            @minimized={{state.minimized}}
            @onMinimizedChange={{ask}}
            @minimizeOnScroll={{true}}
            as |bar|
          >
            <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          </TabBar>
        </div>
      </template>,
    )
    const bar = new TabBarPage()
    await bar.read('isMinimized').should.be.true()
    await scrollTo(bar.scroller, 0, 300)
    await scrollTo(bar.scroller, 0, 100)
    // it asks
    await the(asked).should.eql([false])
    // and stays as the caller says
    await bar.read('isMinimized').should.be.true()
    state.minimized = false
    await scrollTo(bar.scroller, 0, 100)
    await bar.read('isMinimized').should.be.false()
  })

  test('@placement="top" is a centred capsule at the top', async function () {
    await render(
      <template>
        <TabBar @placement="top" as |bar|>
          <bar.Item @href="#home" @current={{true}}>
            <Icon @icon={{House}} /><span>Home</span>
          </bar.Item>
          <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    const surface = bar.part('surface')
    await bar.read('placement').should.equal('top')
    // a top bar is always the capsule
    await bar.read('variant').should.equal('floating')
    await bar.styleOf('element', 'top').should.equal('0px')
    await bar.styleOf('element', 'position').should.equal('sticky')
    // below the top safe area
    await bar.styleOf('element', 'padding-top').should.equal('8px')
    // as narrow as its items
    await the(px(box(surface).width) < px(box(bar.element).width) / 2).should.be.true()
    const before = box(surface).left - box(bar.element).left
    const after = box(bar.element).right - box(surface).right
    // centred
    await the(Math.abs(before - after) <= 1).should.be.true()
    await the(parseFloat(style(surface).borderTopLeftRadius) >= 28).should.be.true()
    await a11yAudit()
  })

  test("it fills an app shell's footer", async function () {
    await render(
      <template>
        <AppShell style="--app-shell-footer-height: 3.0625rem" as |shell|>
          <shell.Main>Content</shell.Main>
          <shell.Footer @material={{false}} @scrollEdge="none">
            <TabBar as |bar|>
              <bar.Item @href="#home" @current={{true}}>
                <Icon @icon={{House}} /><span>Home</span>
              </bar.Item>
              <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            </TabBar>
          </shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    const footer = shell.footer
    const surface = new TabBarPage().part('surface')
    // the footer's width
    await the(px(box(surface).width)).should.equal(px(box(footer).width))
    // and its height
    await the(px(box(surface).height)).should.equal(px(box(footer).height))
    await shell.styleOf('footer', 'height').should.equal('49px')
    await a11yAudit()
  })

  test("at the top of an app shell's header, it adds no second safe-area padding", async function () {
    await render(
      <template>
        <AppShell style="--jn-safe-top: 40px" as |shell|>
          <shell.Header @material={{false}} @scrollEdge="none">
            <TabBar @placement="top" as |bar|>
              <bar.Item @href="#home" @current={{true}}>
                <Icon @icon={{House}} /><span>Home</span>
              </bar.Item>
              <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
            </TabBar>
          </shell.Header>
          <shell.Main>Content</shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    // the header keeps clear of the safe area
    await shell.styleOf('header', 'padding-top').should.equal('40px')
    // so the bar adds only its gap
    await new TabBarPage().styleOf('element', 'padding-top').should.equal('8px')
    await a11yAudit()
  })

  test('Tab moves through its links, and focus shows a ring', async function () {
    await render(
      <template>
        <TabBar as |bar|>
          <bar.Item @href="#home"><Icon @icon={{House}} /><span>Home</span></bar.Item>
          <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>Inbox</span></bar.Item>
          <bar.Search @href="#search" />
        </TabBar>
      </template>,
    )
    const bar = new TabBarPage()
    await tab()
    await bar.isFocusedAt(bar.items[0]!).should.be.true()
    await tab()
    await bar.isFocusedAt(bar.items[1]!).should.be.true()
    await tab()
    await bar.isFocusedAt('search').should.be.true()
    // The test window may not have focus, so `:focus-visible` may not match: read the rule.
    const ring = focusRule(document.styleSheets)
    // a focus ring
    await the(ring?.style.getPropertyValue('outline').includes('solid')).should.be.true()
    await the(ring?.selectorText.includes('.jn-tab-bar-search:focus-visible')).should.be.true()
    await a11yAudit()
  })

  test('right to left, the order mirrors and the search is at the inline end', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <TabBar @variant="floating" as |bar|>
            <bar.Item @href="#home" @current={{true}}>
              <Icon @icon={{House}} /><span>الرئيسية</span>
            </bar.Item>
            <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>الوارد</span></bar.Item>
            <bar.Search @href="#search" />
          </TabBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new TabBarPage()
    const [first, second] = bar.items
    // the first item is on the right
    await the(box(first!).left >= box(second!).right - 1).should.be.true()
    // the search is on the left
    await the(box(bar.search!).right <= box(second!).left).should.be.true()
    // inside the bar
    await the(box(bar.search!).left >= box(bar.element).left).should.be.true()
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <TabBar @name="bar" as |bar|>
              <bar.Accessory>يعمل الآن</bar.Accessory>
              <bar.Item @href="#home" @current={{true}}>
                <Icon @icon={{House}} /><span>الرئيسية</span>
              </bar.Item>
            </TabBar>
            <TabBar @name="floating" @label="Floating" @variant="floating" as |bar|>
              <bar.Item @href="#home"><Icon @icon={{House}} /><span>الرئيسية</span></bar.Item>
            </TabBar>
            <AppShell as |shell|>
              <shell.Main>المحتوى</shell.Main>
              <shell.Footer @material={{false}} @scrollEdge="none">
                <TabBar @name="footer" @label="Footer" as |bar|>
                  <bar.Item @href="#inbox"><Icon @icon={{Inbox}} /><span>الوارد</span></bar.Item>
                </TabBar>
              </shell.Footer>
            </AppShell>
          </div>
        </DirectionProvider>
      </template>,
    )
    const bar = new TabBarPage('bar')
    await bar.styleOf(bar.part('surface'), 'padding-left').should.equal('40px')
    await bar.styleOf(bar.part('surface'), 'padding-right').should.equal('0px')
    await bar.styleOf('accessory', 'padding-left').should.equal('56px')
    await bar.styleOf('accessory', 'padding-right').should.equal('16px')
    const floating = new TabBarPage('floating')
    await floating.styleOf('element', 'padding-left').should.equal('56px')
    await floating.styleOf('element', 'padding-right').should.equal('16px')
    const footer = new TabBarPage('footer')
    // over the footer's own room
    await footer.styleOf('element', 'margin-left').should.equal('-40px')
    await footer.styleOf('element', 'margin-right').should.equal('0px')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      await render(
        <template>
          <TabBar as |bar|>
            <bar.Item @href="#a" @badge={{3}}><span>⟦inbox⟧</span></bar.Item>
            <bar.Item @href="#b" @badge={{true}}><span>⟦more⟧</span></bar.Item>
            <bar.Search />
          </TabBar>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
