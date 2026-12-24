import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, StatusBar, TitleBar, WindowFrame } from '@ember-joinery/ember'
import {
  StatusBarHarness,
  TitleBarHarness,
  WindowFrameHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'
import { Frame } from 'test-app/tests/helpers/harnesses/components/window-frame'

const box = (element: Element) => element.getBoundingClientRect()
const style = (element: Element) => getComputedStyle(element)

module('Integration | components | window-frame', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a labelled section with its regions in a grid', async function () {
    await render(
      <template>
        <WindowFrame @name="mail" @titleId="mail-title" style="height: 300px" as |frame|>
          <frame.TitleBar>
            <TitleBar as |bar|>
              <bar.Title id="mail-title" @as="h2">Mail</bar.Title>
            </TitleBar>
          </frame.TitleBar>
          <frame.Sidebar><a href="#inbox">Inbox</a></frame.Sidebar>
          <frame.Body><Button>Compose</Button></frame.Body>
          <frame.StatusBar>
            <StatusBar as |bar|><bar.Item>3 messages</bar.Item></StatusBar>
          </frame.StatusBar>
        </WindowFrame>
      </template>,
    )
    const frame = new Frame('mail')
    await frame.tagNameOf('element').should.equal('section')
    await frame.attributeOf('element', 'role').should.be.null()
    await frame.attributeOf('element', 'aria-labelledby').should.equal('mail-title')
    await frame.attributeOf('element', 'data-jn-window-frame').should.not.be.null()
    await frame.attributeOf('element', 'data-variant').should.equal('window')
    await frame.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await frame.attributeOf('element', 'data-fill').should.be.null()
    await frame.attributeOf('element', 'data-inactive').should.be.null()
    await frame.attributeOf('element', 'data-slot').should.be.null()
    await frame.read('label').should.equal('Mail')
    await frame.read('variant').should.equal('window')
    await frame.read('isFill').should.be.false()
    await frame.read('isInactive').should.be.false()
    await frame.read('hasFullHeightSidebar').should.be.false()
    await frame.read('has', 'title-bar').should.be.true()
    await the(frame.find(TitleBarHarness).title).should.equal('Mail')
    await the(frame.find(StatusBarHarness).items).should.eql(['3 messages'])

    // the style sheet lays it out
    await frame.styleOf('element', 'display').should.equal('grid')
    // an in-page window has a border
    await frame.styleOf('element', 'border-top-width').should.equal('1px')
    // a radius
    await frame.styleOf('element', 'border-top-left-radius').should.not.equal('0px')
    // and a shadow
    await frame.styleOf('element', 'box-shadow').should.not.equal('none')
    // the title bar is on top
    await the(box(frame.titleBar).bottom <= box(frame.body).top + 1).should.be.true()
    // the sidebar is beside the body
    await the(box(frame.sidebar).right <= box(frame.body).left + 1).should.be.true()
    // the sidebar starts under the title bar
    await the(box(frame.sidebar).top >= box(frame.titleBar).bottom - 1).should.be.true()
    // the status bar is last
    await the(box(frame.statusBar).top >= box(frame.body).bottom - 1).should.be.true()
    // at the bottom of the frame
    await the(
      Math.abs(box(frame.statusBar).bottom - box(frame.element).bottom) <= 2,
    ).should.be.true()

    await tab()
    // Tab goes to the first control in it: the frame takes no focus
    await frame.isFocusedAt('sidebarLink').should.be.true()
    await a11yAudit()
  })

  test('it renders only the regions it is given, named by aria-label', async function (assert) {
    await render(
      <template>
        <WindowFrame aria-label="Notes" as |frame|>
          <frame.Body>Content</frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    await frame.read('label').should.equal('Notes')
    await frame.attributeOf('element', 'aria-labelledby').should.be.null()
    await frame.read('has', 'body').should.be.true()
    await frame.read('has', 'title-bar').should.be.false()
    await frame.read('has', 'sidebar').should.be.false()
    await frame.read('has', 'status-bar').should.be.false()
    assert.throws(() => frame.sidebar, /no sidebar/)
    await a11yAudit()
  })

  test('the body scrolls, and the bars stay', async function () {
    await render(
      <template>
        <WindowFrame aria-label="Long" style="height: 200px" as |frame|>
          <frame.TitleBar><div style="height: 40px">Bar</div></frame.TitleBar>
          <frame.Body>
            <Button>More</Button>
            <div style="height: 1000px">Long</div>
          </frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    await frame.styleOf('body', 'overflow-y').should.equal('auto')
    // it has more than fits
    await the(frame.body.scrollHeight > frame.body.clientHeight).should.be.true()
    // and stays in the frame
    await the(box(frame.body).bottom <= box(frame.element).bottom + 1).should.be.true()
    await a11yAudit()
  })

  test('@fullHeightSidebar runs the sidebar beside the title bar', async function () {
    await render(
      <template>
        <WindowFrame
          aria-label="Files"
          @fullHeightSidebar={{true}}
          style="height: 300px"
          as |frame|
        >
          <frame.TitleBar><div style="height: 40px">Bar</div></frame.TitleBar>
          <frame.Sidebar><a href="#recent">Recent</a></frame.Sidebar>
          <frame.Body>Content</frame.Body>
          <frame.StatusBar><div style="height: 24px">Status</div></frame.StatusBar>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    await frame.read('hasFullHeightSidebar').should.be.true()
    // the sidebar starts where the title bar does
    await the(Math.abs(box(frame.sidebar).top - box(frame.titleBar).top) <= 1).should.be.true()
    // and is beside it
    await the(box(frame.sidebar).right <= box(frame.titleBar).left + 1).should.be.true()
    // down to the bottom
    await the(
      Math.abs(box(frame.sidebar).bottom - box(frame.statusBar).bottom) <= 1,
    ).should.be.true()
    await frame.classesOf('sidebar').should.include('jn-material')
    await frame.attributeOf('sidebar', 'data-material').should.equal('sidebar')
    await a11yAudit()
  })

  test('@fill fills the viewport with no radius, border or shadow', async function () {
    await render(
      <template>
        <WindowFrame aria-label="App" @fill={{true}} as |frame|>
          <frame.Body>Content</frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new WindowFrameHarness()
    await frame.read('isFill').should.be.true()
    // 100dvh
    await the(frame.element.offsetHeight).should.equal(window.innerHeight)
    await frame.styleOf('element', 'border-top-width').should.equal('0px')
    await frame.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await frame.styleOf('element', 'box-shadow').should.equal('none')
    await a11yAudit()
  })

  test('@variant: settings is content sized, a panel has a small title bar, a HUD is dark', async function () {
    await render(
      <template>
        <div style="width: 900px; height: 400px">
          <WindowFrame @name="window" aria-label="Window" as |frame|>
            <frame.Body>Content</frame.Body>
          </WindowFrame>
        </div>
        <div style="width: 900px">
          <WindowFrame @name="settings" @variant="settings" aria-label="Settings" as |frame|>
            <frame.Body><div style="height: 120px">General</div></frame.Body>
          </WindowFrame>
          <WindowFrame @name="panel" @variant="panel" aria-label="Inspector" as |frame|>
            <frame.TitleBar>
              <TitleBar as |bar|><bar.Title @as="h2">Inspector</bar.Title></TitleBar>
            </frame.TitleBar>
            <frame.Body>Content</frame.Body>
          </WindowFrame>
          <WindowFrame @name="hud" @variant="hud" aria-label="Colours" as |frame|>
            <frame.TitleBar>
              <TitleBar as |bar|><bar.Title @as="h2">Colours</bar.Title></TitleBar>
            </frame.TitleBar>
            <frame.Body>Content</frame.Body>
          </WindowFrame>
        </div>
      </template>,
    )
    const frame = new WindowFrameHarness('window')
    // a window is sized by its container
    await frame.styleOf('element', 'width').should.equal('900px')
    await frame.styleOf('element', 'height').should.equal('400px')

    const settings = new WindowFrameHarness('settings')
    await settings.read('variant').should.equal('settings')
    // a fixed width
    await settings.styleOf('element', 'width').should.equal('640px')
    // as tall as its content
    await the(settings.element.offsetHeight).should.equal(122)

    const panel = new WindowFrameHarness('panel')
    await panel.read('variant').should.equal('panel')
    // a smaller title bar
    await the(style(panel.find(TitleBarHarness).element).height).should.equal('29px')
    // a stronger shadow
    await panel.styleOf('element', 'box-shadow').should.not.equal(style(frame.element).boxShadow)

    const hud = new WindowFrameHarness('hud')
    await hud.read('variant').should.equal('hud')
    await hud.classesOf('element').should.include('jn-material')
    await hud.attributeOf('element', 'data-material').should.equal('hud')
    // the hud surface
    await hud
      .styleOf('element', 'background-color')
      .should.not.equal(style(frame.element).backgroundColor)
    // its title bar shows the surface
    await the(style(hud.find(TitleBarHarness).element).backgroundColor).should.equal(
      'rgba(0, 0, 0, 0)',
    )
    await a11yAudit()
  })

  test('@inactive lightens the shadow', async function () {
    await render(
      <template>
        <WindowFrame @name="active" aria-label="Active" as |frame|>
          <frame.Body><Button>Content</Button></frame.Body>
        </WindowFrame>
        <WindowFrame @name="inactive" @inactive={{true}} aria-label="Inactive" as |frame|>
          <frame.TitleBar>
            <TitleBar @inactive={{false}} as |bar|>
              <bar.Title @as="h2">Inactive</bar.Title>
            </TitleBar>
          </frame.TitleBar>
          <frame.Body><p
              id="reference"
              style="color: var(--muted-foreground)"
            >Content</p></frame.Body>
        </WindowFrame>
      </template>,
    )
    const active = new WindowFrameHarness('active')
    const inactive = new Frame('inactive')
    await active.read('isInactive').should.be.false()
    await inactive.read('isInactive').should.be.true()
    await inactive.attributeOf('element', 'data-inactive').should.not.be.null()
    await inactive
      .styleOf('element', 'box-shadow')
      .should.not.equal(style(active.element).boxShadow)
    // a title bar in an inactive frame is dimmed too
    await the(style(inactive.find(TitleBarHarness).titleElement).color).should.equal(
      style(inactive.reference).color,
    )
    await a11yAudit()
  })

  test('its inner radius is its radius less its inset and border', async function () {
    await render(
      <template>
        <WindowFrame
          aria-label="Inset"
          style="--window-frame-radius: 20px; --window-frame-inset: 4px"
          as |frame|
        >
          <frame.Body>
            <div id="inner" style="border-radius: var(--window-frame-inner-radius)">Content</div>
          </frame.Body>
        </WindowFrame>
      </template>,
    )
    const frame = new Frame()
    await frame.styleOf('element', 'border-top-left-radius').should.equal('20px')
    await frame.styleOf('element', 'padding-top').should.equal('4px')
    await frame.styleOf('inner', 'border-top-left-radius').should.equal('15px')
    await a11yAudit()
  })

  test("native vibrancy: the frame is clear behind its sidebar, and its body has the page's colour", async function () {
    await render(
      <template>
        <div data-jn-material="native">
          <WindowFrame @name="native" @fill={{true}} as |frame|>
            <frame.Sidebar>Folders</frame.Sidebar>
            <frame.Body>Notes</frame.Body>
          </WindowFrame>
        </div>
        <WindowFrame @name="plain" as |frame|>
          <frame.Body>Notes</frame.Body>
        </WindowFrame>
      </template>,
    )
    const clear = 'rgba(0, 0, 0, 0)'
    const native = new WindowFrameHarness('native')
    const background = (element: Element) => getComputedStyle(element).backgroundColor
    // the window shows through the frame
    await the(background(native.element)).should.equal(clear)
    // and through the sidebar, which draws no blur of its own
    await native.styleOf('sidebar', 'backdrop-filter', '::before').should.equal('none')
    // the body is opaque
    await the(background(native.body)).should.not.equal(clear)
    // a frame outside it keeps its colour
    await the(background(new WindowFrameHarness('plain').element)).should.not.equal(clear)
  })

  test('right to left, the sidebar is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <WindowFrame aria-label="البريد" style="height: 200px" as |frame|>
            <frame.Sidebar><a href="#inbox">الوارد</a></frame.Sidebar>
            <frame.Body>المحتوى</frame.Body>
          </WindowFrame>
        </DirectionProvider>
      </template>,
    )
    const frame = new WindowFrameHarness()
    await the(box(frame.sidebar).left >= box(frame.body).right - 1).should.be.true()
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function () {
      await render(
        <template>
          <WindowFrame aria-label="⟦window⟧" as |frame|>
            <frame.Sidebar>⟦sidebar⟧</frame.Sidebar>
            <frame.Body>⟦body⟧</frame.Body>
          </WindowFrame>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
