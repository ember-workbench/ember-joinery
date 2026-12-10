import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, TitleBar, Toolbar } from '@ember-joinery/ember'
import {
  TitleBarHarness,
  ToolbarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'
import { TitleBarPage } from 'test-app/tests/helpers/harnesses/components/title-bar'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)
const region = (element: Element) => style(element).getPropertyValue('-webkit-app-region')

/** The test container is drawn scaled: a measured distance divided by this is a CSS length. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return container.getBoundingClientRect().width / container.offsetWidth
}

module('Integration | components | title-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a header with its parts in a row', async function () {
    await render(
      <template>
        <TitleBar @name="main" @inactive={{false}} as |bar|>
          <bar.Leading><Button @variant="ghost">Back</Button></bar.Leading>
          <bar.Title @subtitle="3 messages">Inbox</bar.Title>
          <bar.Center>Centre</bar.Center>
          <bar.Trailing><Button @variant="ghost">Share</Button></bar.Trailing>
        </TitleBar>
      </template>,
    )
    const bar = new TitleBarHarness('main')
    await bar.tagNameOf('element').should.equal('header')
    await bar.classesOf('element').should.include('jn-material')
    await bar.attributeOf('element', 'data-jn-title-bar').should.not.be.null()
    await bar.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await bar.attributeOf('element', 'data-slot').should.be.null()
    await bar.attributeOf('element', 'data-material').should.equal('bar')
    await bar.attributeOf('element', 'data-scroll-edge').should.equal('hard')
    await bar.attributeOf('element', 'data-variant').should.equal('unified')
    await bar.attributeOf('element', 'data-controls').should.equal('none')
    await bar.attributeOf('element', 'data-draggable').should.not.be.null()
    await bar.attributeOf('element', 'data-inactive').should.be.null()
    await bar.read('title').should.equal('Inbox')
    await bar.read('subtitle').should.equal('3 messages')
    await bar.read('variant').should.equal('unified')
    await bar.read('controls').should.equal('none')
    await bar.read('isDraggable').should.be.true()
    await bar.read('isInactive').should.be.false()
    await bar.tagNameOf('titleElement').should.equal('h1')
    await bar.attributeOf('titleElement', 'data-jn-title-bar-title').should.not.be.null()
    await bar.attributeOf('leading', 'data-jn-title-bar-leading').should.not.be.null()
    await bar.textOf('leading').should.equal('Back')
    await bar.attributeOf('center', 'data-jn-title-bar-center').should.not.be.null()
    await bar.textOf('center').should.equal('Centre')
    await bar.attributeOf('trailing', 'data-jn-title-bar-trailing').should.not.be.null()
    await bar.textOf('trailing').should.equal('Share')
    // no toolbar row
    await bar.read('toolbar').should.be.null()
    // no mock controls
    await bar.read('trafficLights').should.be.null()

    // the style sheet lays it out
    await bar.styleOf('element', 'display').should.equal('flex')
    // a unified row is 3.25rem
    await bar.styleOf('leading', 'height').should.equal('52px')
    // a hard scroll edge
    await bar.styleOf('element', 'border-bottom-width').should.equal('1px')
    // leading, then the title
    await the(box(bar.leading!).right <= box(bar.titleElement).left + 1).should.be.true()
    // then the centre
    await the(box(bar.titleElement).right <= box(bar.center!).left + 1).should.be.true()
    // trailing is at the end
    await the(box(bar.element).right - box(bar.trailing!).right < 20 * scale()).should.be.true()
    await a11yAudit()
  })

  test('@variant sets the height, and expanded puts the toolbar row under the title', async function () {
    await render(
      <template>
        <section aria-label="Compact">
          <TitleBar @name="compact" @variant="unified-compact" as |bar|>
            <bar.Title @as="h2">Compact</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="Expanded">
          <TitleBar @name="expanded" @variant="expanded" as |bar|>
            <bar.Title @as="h2">Expanded</bar.Title>
            <bar.Toolbar>
              <Toolbar @name="tools" aria-label="Tools" as |t|>
                <Button @variant="ghost" {{t.item}}>One</Button>
                <Button @variant="ghost" {{t.item}}>Two</Button>
              </Toolbar>
            </bar.Toolbar>
          </TitleBar>
        </section>
      </template>,
    )
    const compact = new TitleBarHarness('compact')
    await compact.read('variant').should.equal('unified-compact')
    await compact.tagNameOf('titleElement').should.equal('h2')
    // a compact row is 2.375rem, and its line
    await compact.styleOf('element', 'height').should.equal('39px')
    await the(style(compact.element).getPropertyValue('--title-bar-height').trim()).should.equal(
      '2.375rem',
    )

    const expanded = new TitleBarHarness('expanded')
    await expanded.read('variant').should.equal('expanded')
    await expanded.attributeOf('toolbar', 'data-jn-title-bar-toolbar').should.not.be.null()
    // the toolbar row is under the title row
    await the(box(expanded.toolbar!).top >= box(expanded.titleElement).bottom - 1).should.be.true()
    // and runs the width of the bar
    await the(
      Math.abs(box(expanded.toolbar!).width - box(expanded.element).width) < 40 * scale(),
    ).should.be.true()

    const tools = new ToolbarHarness('tools')
    await tools.focus()
    await tools.press('ArrowRight')
    // the Toolbar keeps its arrow keys inside a part
    await tools.read('focusedLabel').should.equal('Two')
    await a11yAudit()
  })

  test('it is a drag region, but for its controls and the parts marked data-no-drag', async function () {
    await render(
      <template>
        <section aria-label="Drag">
          <TitleBar @name="drag" as |bar|>
            <bar.Leading><Button>Back</Button></bar.Leading>
            <bar.Title @as="h2">Drag</bar.Title>
            <bar.Trailing data-no-drag>Still</bar.Trailing>
          </TitleBar>
        </section>
        <section aria-label="Fixed">
          <TitleBar @name="fixed" @draggable={{false}} as |bar|>
            <bar.Title @as="h2">Fixed</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    const drag = new TitleBarPage('drag')
    await drag.read('isDraggable').should.be.true()
    await the(region(drag.element)).should.equal('drag')
    await the(region(drag.leadingButton.element)).should.equal('no-drag')
    await the(region(drag.trailing!)).should.equal('no-drag')

    const fixed = new TitleBarHarness('fixed')
    await fixed.read('isDraggable').should.be.false()
    await fixed.attributeOf('element', 'data-draggable').should.be.null()
    await the(region(fixed.element)).should.not.equal('drag')

    await tab()
    // Tab goes to its first control: the bar itself takes no focus
    await the(document.activeElement).should.equal(drag.leadingButton.element)
    await a11yAudit()
  })

  test('@controls="start" keeps room for the window controls, 78px or what the app set', async function () {
    await render(
      <template>
        <section aria-label="Default">
          <TitleBar @name="default" @controls="start" as |bar|>
            <bar.Title @as="h2">Default</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="App" style="--jn-window-controls-inset: 60px">
          <TitleBar @name="app" @controls="start" as |bar|>
            <bar.Title @as="h2">App</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="None">
          <TitleBar @name="none" as |bar|>
            <bar.Title @as="h2">None</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    await new TitleBarHarness('default').read('controls').should.equal('start')
    await new TitleBarHarness('default').styleOf('element', 'padding-left').should.equal('78px')
    await new TitleBarHarness('app').styleOf('element', 'padding-left').should.equal('60px')
    await new TitleBarHarness('none').styleOf('element', 'padding-left').should.equal('12px')
    await a11yAudit()
  })

  test('@controls="overlay" takes its place and size from the title bar area', async function () {
    await render(
      <template>
        <div
          style="width: 600px; --jn-titlebar-x: 80px; --jn-titlebar-width: 400px; --jn-titlebar-height: 33px"
        >
          <TitleBar @name="overlay" @controls="overlay" as |bar|>
            <bar.Title>Overlay</bar.Title>
          </TitleBar>
        </div>
        <div style="width: 600px">
          <section aria-label="Tab">
            <TitleBar @name="tab" @controls="overlay" as |bar|>
              <bar.Title @as="h2">Tab</bar.Title>
            </TitleBar>
          </section>
        </div>
      </template>,
    )
    const overlay = new TitleBarHarness('overlay')
    await overlay.read('controls').should.equal('overlay')
    await overlay.styleOf('element', 'margin-left').should.equal('80px')
    await overlay.styleOf('element', 'width').should.equal('400px')
    // the height of the area, and its line
    await overlay.styleOf('element', 'height').should.equal('34px')

    const inTab = new TitleBarHarness('tab')
    // the full width in a browser tab
    await inTab.styleOf('element', 'width').should.equal('600px')
    // and its own height
    await inTab.styleOf('element', 'height').should.equal('53px')
    await a11yAudit()
  })

  test('it is inactive while the window has no focus, and @inactive forces it', async function () {
    await render(
      <template>
        <section aria-label="Window">
          <TitleBar @name="window" as |bar|>
            <bar.Title @as="h2">Window</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="Forced">
          <TitleBar @name="forced" @inactive={{true}} as |bar|>
            <bar.TrafficLights />
            <bar.Title @as="h2">Forced</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="Active">
          <TitleBar @name="active" @inactive={{false}} as |bar|>
            <bar.TrafficLights />
            <bar.Title @as="h2">Active</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    const bar = new TitleBarHarness('window')
    const forced = new TitleBarPage('forced')
    const active = new TitleBarPage('active')

    window.dispatchEvent(new Event('blur'))
    await settled()
    // the window lost focus
    await bar.read('isInactive').should.be.true()
    await bar.attributeOf('element', 'data-inactive').should.not.be.null()
    await forced.read('isInactive').should.be.true()
    // @inactive={{false}} keeps it active
    await active.read('isInactive').should.be.false()

    window.dispatchEvent(new Event('focus'))
    await settled()
    // the window has focus again
    await bar.read('isInactive').should.be.false()
    // @inactive={{true}} keeps it inactive
    await forced.read('isInactive').should.be.true()

    // an inactive title is dimmed
    await forced.styleOf('titleElement', 'color').should.not.equal(style(active.titleElement).color)
    const [close] = forced.lights
    const [activeClose] = active.lights
    // and the mock controls lose their colours
    await active
      .styleOf(close!, 'background-color')
      .should.not.equal(style(activeClose!).backgroundColor)
    await a11yAudit()
  })

  test('TrafficLights draws three decorative circles', async function () {
    await render(
      <template>
        <TitleBar @inactive={{false}} as |bar|>
          <bar.TrafficLights />
          <bar.Title>Mock</bar.Title>
        </TitleBar>
      </template>,
    )
    const bar = new TitleBarPage()
    const lights = bar.trafficLights!
    await bar.attributeOf('trafficLights', 'aria-hidden').should.equal('true')
    await bar.read('lights').should.have.length(3)
    await bar.styleOf(bar.lights[0]!, 'width').should.equal('12px')
    await bar.styleOf(bar.lights[0]!, 'border-top-left-radius').should.equal('9999px')
    // close, minimize and zoom each have a colour
    await the(new Set(bar.lights.map(light => style(light).backgroundColor)).size).should.equal(3)
    // before the title
    await the(box(lights).right <= box(bar.titleElement).left + 1).should.be.true()
    await a11yAudit()
  })

  test('@scrollEdge picks what it draws where content scrolls under it', async function () {
    await render(
      <template>
        <section aria-label="Soft">
          <TitleBar @name="soft" @scrollEdge="soft" as |bar|>
            <bar.Title @as="h2">Soft</bar.Title>
          </TitleBar>
        </section>
        <section aria-label="None">
          <TitleBar @name="none" @scrollEdge="none" as |bar|>
            <bar.Title @as="h2">None</bar.Title>
          </TitleBar>
        </section>
      </template>,
    )
    await new TitleBarHarness('soft')
      .attributeOf('element', 'data-scroll-edge')
      .should.equal('soft')
    const none = new TitleBarHarness('none')
    await none.attributeOf('element', 'data-scroll-edge').should.be.null()
    await none.styleOf('element', 'border-bottom-width').should.equal('0px')
    await a11yAudit()
  })

  test('it keeps clear of the top safe area', async function () {
    await render(
      <template>
        <div style="--jn-safe-top: 20px">
          <TitleBar as |bar|>
            <bar.Title>Notch</bar.Title>
          </TitleBar>
        </div>
      </template>,
    )
    await new TitleBarHarness().styleOf('element', 'padding-top').should.equal('20px')
    await a11yAudit()
  })

  test('right to left, leading and the controls inset are on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <TitleBar @controls="start" as |bar|>
            <bar.Leading><Button @variant="ghost">رجوع</Button></bar.Leading>
            <bar.Title>البريد</bar.Title>
            <bar.Trailing><Button @variant="ghost">مشاركة</Button></bar.Trailing>
          </TitleBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new TitleBarHarness()
    // the inset follows
    await bar.styleOf('element', 'padding-right').should.equal('78px')
    await bar.styleOf('element', 'padding-left').should.equal('12px')
    // leading is on the right
    await the(box(bar.leading!).left >= box(bar.titleElement).right - 1).should.be.true()
    // trailing on the left
    await the(box(bar.trailing!).right <= box(bar.titleElement).left + 1).should.be.true()
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <TitleBar @controls="start" as |bar|>
              <bar.Title>البريد</bar.Title>
            </TitleBar>
          </div>
        </DirectionProvider>
      </template>,
    )
    const bar = new TitleBarHarness()
    // the inset and the safe area
    await bar.styleOf('element', 'padding-left').should.equal('52px')
    // the controls inset only
    await bar.styleOf('element', 'padding-right').should.equal('78px')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function () {
      await render(
        <template>
          <TitleBar as |bar|>
            <bar.TrafficLights />
            <bar.Title @subtitle="⟦subtitle⟧">⟦title⟧</bar.Title>
          </TitleBar>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
