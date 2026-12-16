import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShell,
  Button,
  Inspector,
  ShellToolbarItems,
  SidebarProvider,
  SplitView,
  WindowFrame,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  InspectorHarness,
  ShellToolbarHarness,
  SplitViewHarness,
  WindowFrameHarness,
  POSTURE_INPUTS,
  SidebarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { SplitViewPage } from 'test-app/tests/helpers/harnesses/components/split-view'

type Mode = 'auto' | 'on' | 'off'

const box = (element: Element) => element.getBoundingClientRect()

/** Whether `a` comes before `b` in the document, and so in the tab order. */
const before = (a: Element, b: Element) =>
  Boolean(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING)

class State {
  @tracked toolbar: Mode = 'on'
}

module('Integration | components | shell-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('an app shell renders the rail at the right, with the page items in it', async function () {
    await render(
      <template>
        <AppShell @name="app" @toolbar="on" as |shell|>
          <shell.Header>
            {{#unless shell.hasToolbar}}<button type="button">Menu</button>{{/unless}}
            Acme
          </shell.Header>
          <shell.Toolbar>
            <Button aria-label="Menu">≡</Button>

          </shell.Toolbar>
          <shell.Main>
            <h1>Posts</h1>
            <ShellToolbarItems>
              <Button>New post</Button>
              <Button>Refresh</Button>
            </ShellToolbarItems>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    await the(shell.hasShellToolbar).should.be.true()
    const rail = shell.shellToolbar
    await rail.tagNameOf().should.equal('aside')
    await rail.attributeOf('element', 'aria-label').should.equal('Toolbar')
    // the page items are in the rail
    await rail.read('itemNames').should.eql(['New post', 'Refresh'])
    // and not in the page
    await shell.textOf('main').should.not.include('New post')
    // the app hides its header trigger
    await shell.textOf('header').should.not.include('Menu')

    // at the right
    await the(Math.abs(box(rail.element).right - box(shell.element).right) < 1).should.be.true()
    // from the top
    await the(box(rail.element).top <= box(shell.header).top + 1).should.be.true()
    // the content stops at it
    await the(box(shell.main).right <= box(rail.element).left + 1).should.be.true()
    // the safe area, at least 4.5rem
    await rail.styleOf('element', 'width').should.equal('72px')
    // the toolbar comes after the content
    await the(before(shell.main, rail.element)).should.be.true()
    await a11yAudit()
  })

  test('the rail runs the full height in both layouts', async function () {
    for (const layout of ['default', 'alt'] as const) {
      await render(
        <template>
          <AppShell @name="app" @layout={{layout}} @toolbar="on" as |shell|>
            <shell.Header>Acme</shell.Header>
            <shell.Sidebar>Nav</shell.Sidebar>
            <shell.Main>Content</shell.Main>
            <shell.Footer>Status</shell.Footer>
          </AppShell>
        </template>,
      )
      const shell = new AppShellHarness('app')
      const rail = shell.shellToolbar.element
      // beside the header
      await the(box(rail).top <= box(shell.header).top + 1).should.be.true()
      // beside the footer
      await the(box(rail).bottom >= box(shell.footer).bottom - 1).should.be.true()
      // the header stops at it
      await the(box(shell.header).right <= box(rail).left + 1).should.be.true()
    }
    await a11yAudit()
  })

  test('without a rail, the items render in place and the shell is as before', async function (assert) {
    for (const toolbar of ['off', 'auto'] as const) {
      await render(
        <template>
          <AppShell @name="app" @toolbar={{toolbar}} as |shell|>
            <shell.Header>
              {{#unless shell.hasToolbar}}<button type="button">Menu</button>{{/unless}}
            </shell.Header>
            <shell.Main>
              <ShellToolbarItems><Button>New post</Button></ShellToolbarItems>
            </shell.Main>
          </AppShell>
        </template>,
      )
      const shell = new AppShellHarness('app')
      // no rail (the test window is not a Duo)
      await the(shell.hasShellToolbar).should.be.false()
      assert.throws(() => shell.shellToolbar, /no toolbar/)
      // the item is in place
      await shell.textOf('main').should.include('New post')
      // the header keeps its trigger
      await shell.textOf('header').should.include('Menu')
      // the content takes the full width
      await the(Math.abs(box(shell.main).right - box(shell.element).right) < 1).should.be.true()
    }
    await a11yAudit()
  })

  test('without a rail, the grid has its three columns', async function () {
    await render(
      <template>
        <AppShell @name="app" @toolbar="off" as |shell|>
          <shell.Main>Posts</shell.Main>
        </AppShell>
      </template>,
    )
    const columns = await new AppShellHarness('app').styleOf('element', 'grid-template-columns')
    // no column for a rail that is not there
    await the(columns.split(' ')).should.have.length(3)
  })

  test('no root reads the safe areas: they do not describe the strip', async function () {
    await render(
      <template>
        <SplitView @name="notes" @cookieName={{false}} as |view|>
          <view.Detail>Note</view.Detail>
        </SplitView>
        <WindowFrame @name="report" aria-label="Report">Body</WindowFrame>
        <AppShell @name="app" @toolbar="on" as |shell|><shell.Main>Posts</shell.Main></AppShell>
      </template>,
    )
    // the posture comes from the size of the window
    await new FixtureHarness('[data-jn-system-rail-probe]').read('exists').should.be.false()
  })

  test('a Sidebar at the right of an app shell stops at the rail', async function () {
    await render(
      <template>
        <SidebarProvider @name="details" @cookieName={{false}} as |s|>
          <AppShell @name="app" @toolbar="on" as |shell|>
            <shell.Main>Posts</shell.Main>
            <shell.Aside>
              <s.Sidebar @side="right"><s.Content>Details</s.Content></s.Sidebar>
            </shell.Aside>
          </AppShell>
        </SidebarProvider>
      </template>,
    )
    const rail = new AppShellHarness('app').shellToolbar.element
    const sidebar = new SidebarHarness('details').container!
    // the fixed sidebar is beside the rail
    await the(box(sidebar).right <= box(rail).left + 1).should.be.true()
  })

  test('right to left, the rail stays at the physical right, where the device rail is', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <AppShell @name="app" @toolbar="on" as |shell|>
              <shell.Header>Acme</shell.Header>
              <shell.Main><ShellToolbarItems><Button>New post</Button></ShellToolbarItems></shell.Main>
            </AppShell>
          </div>
        </DirectionProvider>
      </template>,
    )
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar.element
    // app shell: at the right
    await the(Math.abs(box(rail).right - box(shell.element).right) < 1).should.be.true()
    // app shell: the content stops at it
    await the(box(shell.main).right <= box(rail).left + 1).should.be.true()
    // app shell: the header stops at it
    await the(box(shell.header).right <= box(rail).left + 1).should.be.true()
    await a11yAudit()

    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl" style="width: 466px; height: 300px">
            <SplitView @name="notes" @toolbar="on" @cookieName={{false}} as |view|>
              <view.Detail>Note</view.Detail>
            </SplitView>
          </div>
        </DirectionProvider>
      </template>,
    )
    const view = new SplitViewHarness('notes')
    // split view: at the right
    await the(
      Math.abs(box(view.shellToolbar.element).right - box(view.element).right) < 1,
    ).should.be.true()
  })

  test('a split view with a rail: a displaced sidebar pushes the detail, and a backdrop stops at the rail', async function () {
    await render(
      <template>
        <div style="width: 500px; height: 300px">
          <SplitView
            @name="displace"
            @mode="displace"
            @toolbar="on"
            @compactBreakpoint={{0}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail @minWidth={{300}}><view.SidebarToggle />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    let view = new SplitViewHarness('displace')
    let rail = view.shellToolbar.element
    await the(view.sidebarLayout).should.equal('displaced')
    const detail = view.detail
    // the detail keeps the width beside the rail
    await the(
      Math.abs(box(detail).width - (box(view.element).width - box(rail).width)) < 2,
    ).should.be.true()
    // the rail stays in view
    await the(Math.abs(box(rail).right - box(view.element).right) < 1).should.be.true()

    await render(
      <template>
        <div style="width: 500px; height: 300px">
          <SplitView
            @name="overlay"
            @mode="overlay"
            @toolbar="on"
            @compactBreakpoint={{0}}
            @defaultVisibility="detail-only"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar><a href="#inbox">Inbox</a></view.Sidebar>
            <view.Detail><view.SidebarToggle /><p>Body</p></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    view = new SplitViewHarness('overlay')
    rail = view.shellToolbar.element
    await view.toggleSidebar()
    // the sidebar is over the detail
    await the(Boolean(view.backdrop)).should.be.true()
    // the backdrop leaves the rail free
    await the(box(view.backdrop!).right <= box(rail).left + 1).should.be.true()
  })

  test('the items move when the rail comes and goes', async function () {
    const state = new State()
    await render(
      <template>
        <AppShell @name="app" @toolbar={{state.toolbar}} as |shell|>
          <shell.Main>
            <ShellToolbarItems><Button>New post</Button></ShellToolbarItems>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    await shell.shellToolbar.read('itemNames').should.eql(['New post'])

    state.toolbar = 'off'
    await rerender()
    await the(shell.hasShellToolbar).should.be.false()
    // back in place
    await shell.textOf('main').should.include('New post')

    state.toolbar = 'on'
    await rerender()
    // in the rail again
    await shell.shellToolbar.read('itemNames').should.eql(['New post'])
    await shell.textOf('main').should.not.include('New post')
    await a11yAudit()
  })

  test('a window frame has a rail only when it fills the viewport', async function () {
    await render(
      <template>
        <div style="height: 300px">
          <WindowFrame @name="window" @toolbar="on" aria-label="Report" as |frame|>
            <frame.Body><ShellToolbarItems><Button>Share</Button></ShellToolbarItems></frame.Body>
          </WindowFrame>
        </div>
      </template>,
    )
    const window = new WindowFrameHarness('window')
    // a window in a page never has a rail
    await the(window.hasShellToolbar).should.be.false()
    await window.textOf('body').should.include('Share')

    await render(
      <template>
        <WindowFrame @name="app" @fill={{true}} @toolbar="on" aria-label="Report" as |frame|>
          <frame.TitleBar>Report</frame.TitleBar>
          <frame.Body><ShellToolbarItems><Button>Share</Button></ShellToolbarItems></frame.Body>
          <frame.StatusBar>1,204 words</frame.StatusBar>
        </WindowFrame>
      </template>,
    )
    const app = new WindowFrameHarness('app')
    await app.shellToolbar.read('itemNames').should.eql(['Share'])
    const rail = app.shellToolbar.element
    // at the right
    await the(Math.abs(box(rail).right - box(app.element).right) < 1).should.be.true()
    // beside the title bar
    await the(box(rail).top <= box(app.titleBar).top + 1).should.be.true()
    // the body stops at it
    await the(box(app.body).right <= box(rail).left + 1).should.be.true()
    await a11yAudit()
  })

  test('a split view and an inspector have a rail only when the app asks', async function () {
    await render(
      <template>
        <div style="width: 466px; height: 400px">
          <SplitView @name="off" @cookieName={{false}} as |view|>
            <view.Detail><ShellToolbarItems><Button>New note</Button></ShellToolbarItems></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    // default off
    await the(new SplitViewHarness('off').hasShellToolbar).should.be.false()

    await render(
      <template>
        <div style="width: 466px; height: 400px">
          <SplitView @name="notes" @toolbar="on" @cookieName={{false}} as |view|>
            <view.Detail><ShellToolbarItems><Button>New note</Button></ShellToolbarItems></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage('notes')
    await view.shellToolbar.read('itemNames').should.eql(['New note'])
    await the(
      Math.abs(box(view.shellToolbar.element).right - box(view.element).right) < 1,
    ).should.be.true()
    const columns = view.group
    // the columns stop at it
    await the(box(columns).right <= box(view.shellToolbar.element).left + 1).should.be.true()

    await render(
      <template>
        <div style="width: 466px; height: 400px">
          <Inspector @name="photo" @toolbar="on" @cookieName={{false}} as |inspector|>
            <inspector.Toolbar><inspector.Trigger /></inspector.Toolbar>
            <inspector.Content>
              <ShellToolbarItems><Button>Crop</Button></ShellToolbarItems>
            </inspector.Content>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness('photo')
    await inspector.shellToolbar.read('itemNames').should.eql(['Crop'])
    // the app put the trigger in the rail
    await the(inspector.shellToolbar.element.contains(inspector.trigger)).should.be.true()
    await the(new InspectorHarness('photo').isOpen).should.be.false()
    await a11yAudit()
  })

  test('nested shells have one rail, from the outermost root', async function () {
    await render(
      <template>
        <AppShell @name="app" @toolbar="on" as |shell|>
          <shell.Main>
            <div style="height: 300px">
              <SplitView @name="mail" @toolbar="on" @cookieName={{false}} as |view|>
                <view.Toolbar><Button>Inner</Button></view.Toolbar>
                <view.Detail>
                  {{if view.hasToolbar "inner sees a toolbar"}}
                  <ShellToolbarItems><Button>Compose</Button></ShellToolbarItems>
                </view.Detail>
              </SplitView>
            </div>
          </shell.Main>
        </AppShell>
      </template>,
    )
    // one rail
    await the(ShellToolbarHarness.findAll()).should.have.length(1)
    const mail = new SplitViewHarness('mail')
    // the inner view renders none
    await the(mail.hasShellToolbar).should.be.false()
    // its hasToolbar is the outer's
    await mail.textOf('detail').should.include('inner sees a toolbar')
    await new AppShellHarness('app').shellToolbar.read('itemNames').should.eql(['Compose'])
    // the inner Toolbar's block goes to the same rail
    await new AppShellHarness('app').shellToolbar.read('controlNames').should.eql(['Inner'])
    await a11yAudit()
  })

  test('an outer root that asks for no rail lets an inner root have it', async function () {
    await render(
      <template>
        <div style="height: 400px">
          <Inspector @name="outer" @cookieName={{false}} as |inspector|>
            <inspector.Content>
              <WindowFrame
                @name="window"
                @fill={{true}}
                @toolbar="on"
                aria-label="Report"
                as |frame|
              >
                <frame.Toolbar><inspector.Trigger /></frame.Toolbar>
                <frame.Body>
                  <ShellToolbarItems><Button>Share</Button></ShellToolbarItems>
                </frame.Body>
              </WindowFrame>
            </inspector.Content>
            <inspector.Pane>Details</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    // the inspector is off
    await the(new InspectorHarness('outer').hasShellToolbar).should.be.false()
    const window = new WindowFrameHarness('window')
    // the window has the rail
    await window.shellToolbar.read('itemNames').should.eql(['Share'])
    // with the inspector trigger
    await the(window.shellToolbar.controls.length).should.equal(1)
    await a11yAudit()
  })

  test("the rail harness finds the rail by itself, with the app's controls first", async function () {
    await render(
      <template>
        <AppShell @toolbar="on" as |shell|>
          <shell.Toolbar><Button aria-label="Menu">≡</Button></shell.Toolbar>
          <shell.Main><ShellToolbarItems><Button>Go</Button></ShellToolbarItems></shell.Main>
        </AppShell>
      </template>,
    )
    const rail = new ShellToolbarHarness()
    await the(rail.label).should.equal('Toolbar')
    await rail.read('itemNames').should.eql(['Go'])
    await rail.read('controlNames').should.eql(['Menu'])
    await a11yAudit()
  })
})

module('Integration | components | shell-toolbar | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('auto renders the rail on the Duo outer screen, and follows a change', async function () {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main><ShellToolbarItems><Button>New post</Button></ShellToolbarItems></shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    await shell.shellToolbar.read('itemNames').should.eql(['New post'])

    posture.set(POSTURE_INPUTS.desktop)
    await settled()
    // no rail
    await the(shell.hasShellToolbar).should.be.false()
    await shell.textOf('main').should.include('New post')

    posture.set(POSTURE_INPUTS.closedPortrait)
    await settled()
    // the rail again
    await the(shell.hasShellToolbar).should.be.true()
    await a11yAudit()
  })

  test('a split view defaults to off, and a window frame needs @fill', async function () {
    await render(
      <template>
        <div style="height: 300px">
          <SplitView @name="off" @cookieName={{false}}><div /></SplitView>
          <WindowFrame @name="window" aria-label="Report"><div /></WindowFrame>
        </div>
      </template>,
    )
    await the(new SplitViewHarness('off').hasShellToolbar).should.be.false()
    await the(new WindowFrameHarness('window').hasShellToolbar).should.be.false()
  })
})
