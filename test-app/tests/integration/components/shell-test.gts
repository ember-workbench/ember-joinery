import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, triggerKeyEvent, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { modifier } from 'ember-modifier'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Menu } from 'lucide'
import {
  AppShell,
  RailAction,
  RailButton,
  RailGroup,
  RailTabs,
  SHELL_HEAD_SCRIPT,
  SHELL_VIEWPORT,
  ShellMenuItems,
  ShellModalItems,
  ShellToolbarItems,
  SidebarProvider,
  SplitView,
  UseShell,
  type AppShellRailBackdrop,
} from '@ember-joinery/ember'
import {
  POSTURE_INPUTS as P,
  RailActionHarness,
  RailButtonHarness,
  RailGroupHarness,
  RailTabsHarness,
  ShellSplashHarness,
  ShellSurfaceHarness,
  ShellToolbarHarness,
  SidebarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import { ShellPage, cssBox as box, near } from 'test-app/tests/helpers/harnesses/components/shell'
import { mirrorCrop } from '@ember-joinery/primitives/shell'

/** Runs `work` with the element when it comes into the document. */
const didInsert = modifier(
  (element: HTMLVideoElement, [work]: [(element: HTMLVideoElement) => void]) => work(element),
)

type Flag = 'sheet' | 'takeOver' | 'modal'

class State {
  @tracked sheet = false
  @tracked takeOver = false
  @tracked modal = false
  @tracked tab = 'posts'
  @tracked ready = true
  @tracked backdrop: AppShellRailBackdrop = 'none'
  /** Whether the app gives the menu set its own controls. */
  @tracked menuItems = false
  picked: string[] = []

  set = (flag: Flag, open: boolean): void => {
    this[flag] = open
  }
  setTab = (tab: string): void => {
    this.tab = tab
  }
  pick = (item: string): void => {
    this.picked.push(item)
  }
}

class Rows {
  @tracked count = 40
}

/** The studio of the lab: a sidebar, page actions, tabs, and one surface of each kind. */
const Studio: TOC<{ Args: { state: State } }> = <template>
  <SidebarProvider @name="nav" @cookieName={{false}} as |s|>
    <AppShell @name="app" @ready={{@state.ready}} @railBackdrop={{@state.backdrop}} as |shell|>
      <shell.Splash><span>Studio</span></shell.Splash>
      <shell.Toolbar><s.Trigger /></shell.Toolbar>
      <shell.Sidebar>
        <s.Sidebar><s.Content><a href="#posts">All posts</a></s.Content></s.Sidebar>
      </shell.Sidebar>
      <shell.Main>
        <h1>Posts</h1>
        <button type="button" {{on "click" (fn shell.captureStarted "camera")}}>Camera on</button>
        <button type="button" {{on "click" shell.captureStopped}}>Camera off</button>
        <output data-test-rail-offset>{{shell.railOffset.top}},{{shell.railOffset.bottom}}</output>
        <ShellToolbarItems>
          <RailGroup @name="post" @label="Post" as |group|>
            <group.Button @label="New post" {{on "click" (fn @state.set "sheet" true)}} />
            <group.Button @label="Preview" {{on "click" (fn @state.set "takeOver" true)}} />
            <group.Menu @label="More" as |menu|>
              <menu.Item @onSelect={{fn @state.pick "pin"}}>Pin</menu.Item>
            </group.Menu>
          </RailGroup>
          <RailTabs
            @name="sections"
            @label="Sections"
            @value={{@state.tab}}
            @onValueChange={{@state.setTab}}
            as |tabs|
          >
            <tabs.Tab @value="posts" @label="Posts" />
            <tabs.Tab @value="cafes" @label="Cafes" />
          </RailTabs>
          <RailAction
            @name="camera"
            @label="New at a cafe"
            {{on "click" (fn @state.set "modal" true)}}
          />
        </ShellToolbarItems>
        {{#if @state.menuItems}}
          <ShellMenuItems>
            <RailButton @name="settings" @label="Settings" />
            <RailButton @name="search" @label="Search" @push={{true}} />
            <RailAction
              @name="menu-camera"
              @label="New at a cafe"
              {{on "click" (fn @state.set "modal" true)}}
            />
          </ShellMenuItems>
        {{/if}}
        <shell.Sheet
          @name="new-post"
          @label="New post"
          @open={{@state.sheet}}
          @onOpenChange={{fn @state.set "sheet"}}
        >
          <button type="button">Save</button>
        </shell.Sheet>
        <shell.TakeOver
          @name="preview"
          @label="Preview"
          @railBackdrop="mirror"
          @open={{@state.takeOver}}
          @onOpenChange={{fn @state.set "takeOver"}}
          as |surface|
        >
          <button type="button" {{on "click" surface.close}}>Done</button>
        </shell.TakeOver>
        <shell.Modal
          @name="camera"
          @label="Camera"
          @open={{@state.modal}}
          @onOpenChange={{fn @state.set "modal"}}
        >
          <:rail as |surface|>
            <RailButton @name="back" @label="Back" {{on "click" surface.close}} />
            <RailGroup @name="lens" @label="Lens" as |group|>
              <group.Button @label="Flip" />
              <group.Menu @label="More" as |menu|>
                <menu.Item @onSelect={{fn @state.pick "grid"}}>Grid</menu.Item>
              </group.Menu>
            </RailGroup>
            <RailAction @name="shutter" @label="Shutter" />
          </:rail>
          <:default><p>The camera</p></:default>
        </shell.Modal>
      </shell.Main>
    </AppShell>
  </SidebarProvider>
</template>

/** A camera for a test: a red picture from a canvas, as a live stream. */
class FakeCamera {
  #source = document.createElement('canvas')
  #stream: MediaStream
  #timer: ReturnType<typeof setInterval>

  constructor() {
    this.#source.width = 320
    this.#source.height = 240
    const paint = this.#source.getContext('2d')!
    paint.fillStyle = 'rgb(255 0 0)'
    const frame = () => paint.fillRect(0, 0, 320, 240)
    frame()
    this.#stream = this.#source.captureStream(30)
    // A stream of a canvas has a new frame only when the canvas is drawn again.
    this.#timer = setInterval(frame, 30)
  }

  play = (video: HTMLVideoElement): void => {
    // The attribute does not set the property on an element that a script makes.
    video.muted = true
    video.srcObject = this.#stream
    void video.play()
  }

  stop(): void {
    clearInterval(this.#timer)
    for (const track of this.#stream.getTracks()) track.stop()
  }
}

/** The red of one pixel of the mirror's canvas. */
const redOf = (canvas: HTMLCanvasElement) =>
  canvas.getContext('2d')!.getImageData(10, 10, 1, 1).data[0]!

interface ViewfinderSignature {
  Args: { state: State; play: (video: HTMLVideoElement) => void }
}

/** A take-over with the mirror of a video: `state.modal` says whether the video is there. */
const Viewfinder: TOC<ViewfinderSignature> = <template>
  <AppShell @name="app" as |shell|>
    <shell.Main><p>Posts</p></shell.Main>
    <shell.TakeOver
      @name="camera"
      @label="Camera"
      @open={{@state.takeOver}}
      @railBackdrop="mirror"
      @railBackdropSource=".viewfinder-video"
    >
      <p>Step 1</p>
      {{#if @state.modal}}
        {{! template-lint-disable require-media-caption }}
        <video
          class="viewfinder-video"
          muted
          playsinline
          style="display: block; width: 100%; height: 100%; object-fit: cover"
          {{didInsert @play}}
        ></video>
      {{/if}}
    </shell.TakeOver>
  </AppShell>
</template>

const escape = () => triggerKeyEvent(document.activeElement ?? document.body, 'keydown', 'Escape')

module('Integration | components | shell | closed in portrait', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, P.closedPortrait)

  test('the rail is in the strip, on the centre line, and the page stops at it', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const rail = shell.shellToolbar
    await the(shell.chrome).should.equal('rail')
    await the(shell.posture).should.equal('closedPortrait')
    await the(shell.stripSide).should.equal('right')
    // the content scrolls in its own box
    await the(shell.isFullscreen).should.be.true()
    await the(rail.chrome).should.equal('rail')

    const root = box(shell.element)
    // the size comes from the posture
    await the(near(root.width, 466) && near(root.height, 678)).should.be.true()
    // the rail starts at the page edge
    await the(near(box(rail.element).left, root.left + 382)).should.be.true()
    // and is the strip
    await the(near(box(rail.element).width, 84)).should.be.true()
    // the content stays in the page
    await the(box(shell.main).right <= root.left + 382 + 1).should.be.true()
    // in the document
    await rail.styleOf('element', 'position').should.equal('absolute')

    const first = rail.setControls()[0]!
    // the first button is under the clock
    await the(near(box(first).top, root.top + 174)).should.be.true()
    // on the centre line of the clock
    await the(near(box(first).left + box(first).width / 2, root.left + 382 + 36)).should.be.true()
    const action = new RailActionHarness('camera').element
    // the main action ends over the bottom
    await the(near(box(action).bottom, root.bottom - 25)).should.be.true()
    // and is larger
    await the(near(box(action).width, 56)).should.be.true()
    await the(near(box(first).width, 48)).should.be.true()
    await a11yAudit()
  })

  test('the rail moves down for the island while the app captures', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const top = () => box(shell.shellToolbar.setControls()[0]!).top - box(shell.element).top
    await shell.pressInMain('Camera on')
    // room for the larger island
    await the(near(top(), 174 + 52)).should.be.true()
    await shell.pressInMain('Camera off')
    await the(near(top(), 174)).should.be.true()
  })

  test('the shell gives the safe offset of the rail, with the room for the island', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const offset = () => shell.element.querySelector('[data-test-rail-offset]')!.textContent
    const css = (name: string) => shell.element.style.getPropertyValue(name)
    await the(offset()).should.equal('174,25')
    await the([css('--jn-rail-top'), css('--jn-rail-bottom')]).should.eql(['174px', '25px'])
    await shell.pressInMain('Camera on')
    await the(offset()).should.equal('226,25')
    await the(css('--jn-rail-top')).should.equal('226px')
  })

  test('the page actions, the tabs and the main action are the main set', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await the(rail.railSet).should.equal('main')
    await the(rail.setControlNames()).should.eql([
      'Toggle Sidebar',
      'Post',
      'Sections',
      'New at a cafe',
    ])
    await the(new RailGroupHarness('post').commands).should.eql(['New post', 'Preview', 'More'])
    await new ShellPage('app').textOf('main').should.not.include('New post')

    const tabs = new RailTabsHarness('sections')
    await the(tabs.selected).should.equal('Posts')
    await tabs.select('Cafes')
    await the(state.tab).should.equal('cafes')
    await the(tabs.selected).should.equal('Cafes')
    await a11yAudit()
  })

  test('a touch in the strip activates the control under it', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const newPost = new RailGroupHarness('post').command('New post')
    await rail.tap(newPost, { drag: 40 })
    // a drag is not a tap
    await the(state.sheet).should.be.false()
    await rail.tap(newPost)
    // the tap found New post by its rectangle
    await the(state.sheet).should.be.true()
    await the(new ShellSurfaceHarness('new-post').isOpen).should.be.true()
  })

  test('a drag that starts in the strip does not pull the document', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const drag = (target: Element) => {
      const event = new Event('touchmove', { bubbles: true, cancelable: true })
      target.dispatchEvent(event)
      return event.defaultPrevented
    }
    // a touch in the strip has <html> as its target
    await the(drag(document.documentElement)).should.be.true()
    // the content scrolls as usual
    await the(drag(new ShellPage('app').main)).should.be.false()
  })

  test('a sheet covers the page only, and the rail stays and works', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const post = new RailGroupHarness('post')
    const trigger = post.command('New post')
    await post.run('New post')
    const sheet = new ShellSurfaceHarness('new-post')
    await the(sheet.kind).should.equal('sheet')
    await the(sheet.label).should.equal('New post')
    await sheet.grown()
    await sheet.attributeOf('element', 'role').should.equal('dialog')
    // focus moves in
    await the(sheet.hasFocus).should.be.true()
    // the page only
    await the(box(sheet.element).right <= box(shell.element).left + 382 + 1).should.be.true()
    // the rail keeps the set of the page
    await the(shell.shellToolbar.railSet).should.equal('main')
    // the page under it is inert
    await the(shell.main.inert).should.be.true()
    // the rail is not
    await the(shell.shellToolbar.element.inert).should.be.false()
    await a11yAudit()

    await escape()
    // Escape closes it through the machine
    await the(state.sheet).should.be.false()
    await the(sheet.exists).should.be.false()
    await the(shell.main.inert).should.be.false()
    // focus goes back
    await shell.read('focused').should.equal(trigger)
  })

  test('a take-over covers the whole screen, with no rail and its text in the page', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    state.takeOver = true
    await settled()
    const takeOver = new ShellSurfaceHarness('preview')
    await the(takeOver.kind).should.equal('takeOver')
    await takeOver.grown()
    // the strip too
    await the(near(box(takeOver.element).width, 466)).should.be.true()
    // the text stays in the page
    await the(near(box(takeOver.inner).width, 382)).should.be.true()
    await the(shell.shellToolbar.railSet).should.equal('none')
    await takeOver.attributeOf('element', 'aria-modal').should.equal('true')
    await a11yAudit()
    await takeOver.press('Done')
    // its own button closes it
    await the(state.takeOver).should.be.false()
    await the(shell.shellToolbar.railSet).should.equal('main')
  })

  test('a modal has its own set in the rail', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await new RailActionHarness('camera').press()
    const modal = new ShellSurfaceHarness('camera')
    await the(modal.kind).should.equal('modal')
    await modal.grown()
    // the whole screen
    await the(near(box(modal.element).width, 466)).should.be.true()
    await the(rail.railSet).should.equal('modal')
    await the(rail.setControlNames()).should.eql(['Back', 'Lens', 'Shutter'])
    await a11yAudit()
    await new RailButtonHarness('back').press()
    await the(state.modal).should.be.false()
    await the(rail.railSet).should.equal('main')
  })

  test('the sidebar is the menu of the shell, and its button stays in place', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const rail = shell.shellToolbar
    const sidebar = new SidebarHarness('nav')
    // closed
    await shell.textOf().should.not.include('All posts')
    await rail.press('Toggle Sidebar')

    const menu = new ShellSurfaceHarness({ within: shell })
    await the(menu.kind).should.equal('menu')
    await menu.textOf().should.include('All posts')
    // full bleed, under the rail
    await the(near(box(menu.element).width, 466)).should.be.true()
    // its rows stay in the page
    await the(near(box(menu.inner).width, 382)).should.be.true()
    await the(rail.railSet).should.equal('menu')
    const [toggle] = rail.setControls()
    await rail.attributeOf(toggle!, 'aria-expanded').should.equal('true')
    // the menu button of each set
    await the(rail.kept.length).should.equal(2)
    // stays where it is
    await the(rail.kept.includes(toggle!)).should.be.true()
    await the(sidebar.exists).should.be.true()
    await a11yAudit()

    await rail.press('Toggle Sidebar')
    // the same button closes it
    await the(menu.exists).should.be.false()
    await the(rail.railSet).should.equal('main')
  })

  test('the trigger of the menu set has the icon and the label of the app, and keeps its place', async function () {
    await render(
      <template>
        <SidebarProvider @name="nav" @cookieName={{false}} as |s|>
          <AppShell @name="app" as |shell|>
            <shell.Toolbar><s.Trigger @icon={{Menu}} @label="Menu" /></shell.Toolbar>
            <shell.Sidebar>
              <s.Sidebar @triggerIcon={{Menu}} @triggerLabel="Menu">
                <s.Content><a href="#posts">All posts</a></s.Content>
              </s.Sidebar>
            </shell.Sidebar>
            <shell.Main><h1>Posts</h1></shell.Main>
          </AppShell>
        </SidebarProvider>
      </template>,
    )
    const shell = new ShellPage('app')
    const rail = shell.shellToolbar
    await rail.read('setControlNames').should.eql(['Menu'])
    const icon = shell.iconOf(rail.setControls()[0]!)

    await rail.press('Menu')
    await rail.read('railSet').should.equal('menu')
    // the same name and the same icon as in the set of the page
    await rail.read('setControlNames').should.eql(['Menu'])
    await the(shell.iconOf(rail.setControls()[0]!)).should.equal(icon)
    // the same control in the same place: it does not move
    await rail.read('keptNames').should.eql(['Menu', 'Menu'])
    await a11yAudit()

    await rail.press('Menu')
    await rail.read('railSet').should.equal('main')
  })

  test('Escape goes back one level: context menu, modal, menu', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await rail.press('Toggle Sidebar')
    state.modal = true
    await settled()
    await the(rail.railSet).should.equal('modal')
    const lens = new RailGroupHarness('lens')
    await lens.toggleMenu()
    await the(lens.isMenuOpen).should.be.true()

    await escape()
    // the context menu first
    await the(lens.isMenuOpen).should.be.false()
    await the(state.modal).should.be.true()
    await escape()
    // then the modal
    await the(state.modal).should.be.false()
    await the(rail.railSet).should.equal('menu')
    await escape()
    // then the menu
    await the(rail.railSet).should.equal('main')
  })

  test("a context menu lists its group's other commands first", async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    await post.read('menuItems').should.eql(['New post', 'Preview', 'Pin'])
    await a11yAudit()
    await post.pick('Pin')
    await the(state.picked).should.eql(['pin'])
    // a pick closes it
    await the(post.isMenuOpen).should.be.false()

    await post.toggleMenu()
    await post.pick('New post')
    // a row of the group runs that command
    await the(state.sheet).should.be.true()
  })

  test('a group with no push is directly under the lead controls, and the tabs start the bottom part', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await rail.moved()
    const [lead, group, tabs, action] = rail.setControls().map(box)
    // the group is 12 px under the menu button
    await the(near(group!.top, lead!.bottom + 12)).should.be.true()
    // the tabs are 12 px over the main action
    await the(near(tabs!.bottom, action!.top - 12)).should.be.true()
    // the free room is between the group and the tabs
    await the(tabs!.top - group!.bottom > 12).should.be.true()
  })

  test('ShellMenuItems give the menu set its controls, after the trigger', async function () {
    const state = new State()
    state.menuItems = true
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const rail = shell.shellToolbar
    await the(rail.setControlNames('main').at(-1)).should.eql('New at a cafe')
    // not in place
    await the(shell.main.contains(new RailButtonHarness('settings').element)).should.be.false()
    await rail.moved()
    const mainAction = box(new RailActionHarness('camera').element)

    await rail.press('Toggle Sidebar')
    await the(rail.railSet).should.equal('menu')
    await the(rail.setControlNames()).should.eql([
      'Toggle Sidebar',
      'Settings',
      'Search',
      'New at a cafe',
    ])
    const menuAction = new RailActionHarness('menu-camera')
    // the main action of the menu set does not animate again
    await the(menuAction.isKept).should.be.true()
    // and that of the page does not
    await the(new RailActionHarness('camera').isKept).should.be.true()
    // a control of the menu only does
    await the(new RailButtonHarness('settings').isKept).should.be.false()
    await rail.moved()
    const kept = box(menuAction.element)
    // same place
    await the(near(kept.top, mainAction.top) && near(kept.left, mainAction.left)).should.be.true()
    const search = box(new RailButtonHarness('search').element)
    // push starts the bottom part of the menu set
    await the(near(search.bottom, kept.top - 12)).should.be.true()
    await a11yAudit()

    await menuAction.press()
    // a control of the menu set works
    await the(state.modal).should.be.true()
  })

  test('ShellMenuItems render nothing when the menu is not a surface of the shell', async function () {
    const state = new State()
    state.menuItems = true
    await render(<template><Studio @state={{state}} /></template>)
    await the(new RailButtonHarness('settings').exists).should.be.true()
    posture.set(P.openLandscape)
    await settled()
    // open: the menu is a column
    await the(new RailButtonHarness('settings').exists).should.be.false()
    posture.set(P.phone)
    await settled()
    // no strip: no menu set
    await the(new RailButtonHarness('settings').exists).should.be.false()
  })

  test('a main action with no push stays in its place in the order, at the top', async function () {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main>
            <ShellToolbarItems>
              <RailAction @name="top" @label="Camera" @push={{false}} />
              <RailTabs @label="Sections" @value="posts" as |tabs|>
                <tabs.Tab @value="posts" @label="Posts" />
              </RailTabs>
            </ShellToolbarItems>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = box(new ShellPage('app').element)
    const action = box(new RailActionHarness('top').element)
    // at the top of the rail
    await the(near(action.top - shell.top, 174)).should.be.true()
    const tabs = box(new RailTabsHarness().element)
    // the tabs are at the bottom
    await the(near(shell.bottom - tabs.bottom, 25)).should.be.true()
  })

  test('ShellModalItems give the rail set of a modal its controls, from in the modal', async function () {
    const state = new State()
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main>
            <shell.Modal
              @name="capture"
              @label="Capture"
              @open={{state.modal}}
              @onOpenChange={{fn state.set "modal"}}
              as |surface|
            >
              <ShellModalItems>
                <RailButton @name="back" @label="Back" {{on "click" surface.close}} />
                <RailAction @name="shutter" @label="Shutter" @push={{false}} />
              </ShellModalItems>
              <p>The camera</p>
            </shell.Modal>
          </shell.Main>
        </AppShell>
      </template>,
    )
    state.modal = true
    await settled()
    const rail = new ShellToolbarHarness()
    await the(rail.railSet).should.equal('modal')
    await the(
      rail.setControls('modal').map(control => control.getAttribute('data-test-jn-name')),
    ).should.eql(['back', 'shutter'])
    await new RailButtonHarness('back').press()
    // a control of the set works
    await the(state.modal).should.be.false()

    posture.set(P.phone)
    state.modal = true
    await settled()
    // no strip: nothing, the modal has its own
    await the(new RailButtonHarness('back').exists).should.be.false()
  })

  test('UseShell gives the shell to a component that is not in the block of the shell', async function () {
    const Where: TOC<{ Args: Record<string, never> }> = <template>
      <UseShell as |shell|><p>{{shell.chrome}}</p></UseShell>
    </template>
    await render(
      <template>
        <AppShell @name="app" as |shell|><shell.Main><Where /></shell.Main></AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    await shell.textOf('main').should.equal('rail')
    posture.set(P.desktop)
    await settled()
    // it follows the posture
    await shell.textOf('main').should.equal('bar')
    await a11yAudit()
  })

  test('the scroll fade marks the shell, for the fade of the content at its edges', async function () {
    await render(
      <template>
        <AppShell @name="app" @scrollFade={{true}} as |shell|>
          <shell.Main><p style="height: 2000px">Posts</p></shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    await shell.attributeOf('element', 'data-scroll-fade').should.not.be.null()
    // the content fades at each edge, with no mask on the scroll box
    await the(shell.scrollFade).should.eql({ top: 40, bottom: 40 })
    await shell.styleOf('main', 'mask-image').should.equal('none')
  })

  test('a touch changes the attributes that drive the motion', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const camera = new RailActionHarness('camera')
    const action = camera.element
    const { left, top, width, height } = await camera.boxOf()
    const touch = (type: string, target: Element) =>
      target.dispatchEvent(
        new PointerEvent(type, {
          clientX: left + width / 2,
          clientY: top + height / 2,
          bubbles: true,
          pointerType: 'touch',
        }),
      )
    // A touch in the strip has <html> as its target.
    touch('pointerdown', document.documentElement)
    // down under the finger
    await camera.attributeOf('element', 'data-down').should.equal('')
    await waitUntil(() => new DOMMatrix(getComputedStyle(action).transform).a < 0.95)
    // it gets small on a transition
    touch('pointerup', document.documentElement)
    await settled()
    await camera.attributeOf('element', 'data-down').should.be.null()
    await the(state.modal).should.be.true()
    // data-on moved to the set of the modal
    await the(rail.railSet).should.equal('modal')
    await new ShellSurfaceHarness('camera').read('isOpen').should.be.true()
    // the spring token is defined
    await camera.styleOf('element', '--jn-spring-bouncy').should.match(/^\s*linear\(/)
  })

  test('a context menu is in the document, in the place of its group', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const post = new RailGroupHarness('post')
    await shell.shellToolbar.moved()
    const group = box(post.element)
    await post.toggleMenu()
    await the(post.isMenuOpen).should.be.true()
    // the machine knows it
    await shell.read('overlay').should.equal('contextMenu')
    const menu = post.menu!
    await post.attributeOf('menu', 'role').should.equal('menu')
    // in the document of the shell
    await the(shell.element.contains(menu)).should.be.true()
    // not in the top layer
    await the(menu.matches(':popover-open')).should.be.false()
    await Promise.all(menu.getAnimations().map(animation => animation.finished))
    const at = box(menu)
    // its own width
    await the(near(at.width, 250)).should.be.true()
    // the top of its group
    await the(near(at.top, group.top)).should.be.true()
    // the outer edge of its group: it grows into the page
    await the(near(at.right, group.right)).should.be.true()
    // the group is gone
    await post.styleOf('element', 'visibility').should.equal('hidden')
    // focus is in it
    await the(menu.contains(shell.focused)).should.be.true()
    // over the controls of the rail
    const over = Number(await post.styleOf(menu.parentElement, 'z-index'))
    const under = Number(await new RailActionHarness('camera').styleOf('element', 'z-index'))
    await the(over > under).should.be.true()

    await triggerKeyEvent(shell.focused!, 'keydown', 'ArrowDown')
    // the arrow keys move in it
    await shell.textOf(shell.focused).should.equal('Preview')
    await a11yAudit()
    await escape()
    await the(post.isMenuOpen).should.be.false()
    await the(post.menu).should.be.null()
    // the group is back
    await post.styleOf('element', 'visibility').should.equal('visible')
    // Escape runs no command
    await the(state.sheet).should.be.false()
  })

  test('a press outside a context menu closes it and does nothing more', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    await rail.tap(new RailActionHarness('camera').element)
    // closed
    await the(post.isMenuOpen).should.be.false()
    // the control under the finger did not run
    await the(state.modal).should.be.false()
  })

  test('the mirror of a take-over shows a video that plays in it', async function () {
    const state = new State()
    const camera = new FakeCamera()
    try {
      await render(<template><Viewfinder @state={{state}} @play={{camera.play}} /></template>)
      const shell = new ShellPage('app')
      state.takeOver = true
      await settled()
      const takeOver = new ShellSurfaceHarness('camera')
      await takeOver.grown()
      await the(shell.railBackdrop).should.equal('mirror')
      // the content of a step with no video
      await shell.textOf('mirrorCopy').should.include('Step 1')
      const stack = takeOver.element.parentElement!
      // the mirror is over the background of the take-over
      const mirrorZ = Number(await shell.styleOf('mirror', 'z-index'))
      await the(mirrorZ > Number(await shell.styleOf(stack, 'z-index'))).should.be.true()

      // The video comes later, as a camera does.
      state.modal = true
      await settled()
      await waitUntil(() => (shell.mirrorMedia?.width ?? 0) > 0, { timeout: 4000 })
      const canvas = shell.mirrorMedia!
      const at = box(canvas)
      // in the strip
      await the(near(at.left, box(shell.element).left + 382)).should.be.true()
      // it fills the strip
      await the(near(at.width, 84) && near(at.height, 678)).should.be.true()
      await waitUntil(() => redOf(canvas) > 200, { timeout: 4000 })
      // its pixels are the picture of the video
    } finally {
      camera.stop()
    }
  })

  test('the mirror shows the video of a take-over that is open from the start', async function () {
    const state = new State()
    state.takeOver = true
    state.modal = true
    const camera = new FakeCamera()
    try {
      await render(<template><Viewfinder @state={{state}} @play={{camera.play}} /></template>)
      const shell = new ShellPage('app')
      await waitUntil(() => (shell.mirrorMedia?.width ?? 0) > 0, { timeout: 4000 })
      await waitUntil(() => redOf(shell.mirrorMedia!) > 200, { timeout: 4000 })
      // the strip shows the picture of the video
      await the(redOf(shell.mirrorMedia!) > 200).should.be.true()
    } finally {
      camera.stop()
    }
  })

  test('the splash covers the whole screen until the app is ready', async function () {
    const state = new State()
    state.ready = false
    await render(<template><Studio @state={{state}} /></template>)
    const splash = new ShellSplashHarness()
    await the(splash.exists).should.be.true()
    // the strip too
    await the(near(box(splash.element).width, 466)).should.be.true()
    await a11yAudit()
    state.ready = true
    await settled()
    await the(splash.exists).should.be.false()
  })

  test('the mirror backdrop is a copy of the content in the strip, and a surface can make its own choice', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    await the(shell.railBackdrop).should.equal('none')
    // no copy with no mirror
    await the(shell.mirror).should.be.null()
    await shell.shellToolbar.styleOf('element', 'backdrop-filter', '::before').should.equal('none')

    state.backdrop = 'mirror'
    await settled()
    await the(shell.railBackdrop).should.equal('mirror')
    const mirror = shell.mirror!
    // inert
    await the(mirror.inert).should.be.true()
    await shell.attributeOf('mirror', 'aria-hidden').should.equal('true')
    await shell.styleOf('mirror', 'pointer-events').should.equal('none')
    // in the strip
    await the(near(box(mirror).left, box(shell.element).left + 382)).should.be.true()
    await the(
      Boolean(shell.main.compareDocumentPosition(mirror) & Node.DOCUMENT_POSITION_FOLLOWING),
    ).should.be.true()
    // the content, again
    await shell.textOf('mirrorCopy').should.include('Posts')
    // nothing in it is active or found by a harness
    await shell.read('mirrorActiveParts').should.equal(0)
    await shell.shellToolbar
      .styleOf('element', 'backdrop-filter', '::before')
      .should.include('blur')

    state.backdrop = 'none'
    state.takeOver = true
    await settled()
    await the(new ShellSurfaceHarness('preview').railBackdrop).should.equal('mirror')
    // the surface on top decides
    await the(shell.railBackdrop).should.equal('mirror')
    // the mirror shows what is on top
    await shell.textOf('mirrorCopy').should.include('Done')
    state.takeOver = false
    await settled()
    await the(shell.railBackdrop).should.equal('none')
    // the copy is gone
    await the(shell.mirror).should.be.null()
  })

  test('a mirror source by selector is found when it comes into the content later', async function () {
    const rows = new Rows()
    const some = (count: number) => count > 40
    await render(
      <template>
        <AppShell @name="app" @railBackdrop="mirror" @railBackdropSource="video.preview" as |shell|>
          <shell.Main>
            <p>Posts</p>
            {{#if (some rows.count)}}<video class="preview" muted playsinline></video>{{/if}}
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    // no video yet: no canvas
    await the(shell.mirrorMedia).should.be.null()
    // the content in its place
    await shell.textOf('mirrorCopy').should.include('Posts')

    rows.count = 41
    await settled()
    await waitUntil(() => shell.mirrorMedia !== null)
    // the video is drawn in a canvas when it comes

    rows.count = 40
    await settled()
    await waitUntil(() => shell.mirrorMedia === null)
    // and the content again when it goes
    await shell.textOf('mirrorCopy').should.include('Posts')
  })

  test('the mirror lays out as the content does, follows its scroll, and is made again after a change', async function () {
    const rows = new Rows()
    const list = (count: number) => Array.from({ length: count }, (_, index) => index + 1)
    await render(
      <template>
        {{! template-lint-disable no-forbidden-elements }}
        <style>
          #only-desktop {
            display: none;
          }
        </style>
        <AppShell @name="app" @railBackdrop="mirror" as |shell|>
          <shell.Main>
            <div id="only-desktop" style="height: 236px">A bar</div>
            <form><input name="title" aria-label="Title" /></form>
            {{#each (list rows.count) as |row|}}<p style="height: 40px">Post {{row}}</p>{{/each}}
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    const copy = shell.mirrorCopy!
    // a part hidden by its id stays hidden
    await shell.styleOf(shell.inMirror('#only-desktop'), 'display').should.equal('none')
    // the copy is as tall as the content
    await the(copy.scrollHeight).should.equal(shell.main.scrollHeight)
    // a form in it does not submit a second time
    await shell.read('mirrorInputNames').should.eql([null])

    shell.main.scrollTop = 300
    await waitUntil(() => new DOMMatrix(getComputedStyle(copy).transform).m42 === -300)
    // the copy moves with the scroll of the content

    rows.count = 41
    await settled()
    // not at once
    await shell.textOf('mirrorCopy').should.not.include('Post 41')
    await waitUntil(() => copy.textContent.includes('Post 41'), { timeout: 2000 })
    await the(copy.scrollHeight).should.equal(shell.main.scrollHeight)
    // The mirror has each id of the content a second time, so that it lays out the same. It is
    // inert and hidden, so the audit does not look in it.
    await a11yAudit({
      include: [['#ember-testing-container']],
      exclude: [['[data-jn-shell-mirror]']],
    })
  })

  test('the edge of a video is drawn in the mirror, turned over, until the mirror goes', async function () {
    const state = new State()
    state.backdrop = 'mirror'
    await render(
      <template>
        <AppShell
          @name="app"
          @railBackdrop={{state.backdrop}}
          @railBackdropSource="#camera"
          as |shell|
        >
          <shell.Main>
            {{! template-lint-disable require-media-caption }}
            <video
              id="camera"
              muted
              playsinline
              style="display: block; width: 100%; height: 400px"
            ></video>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    const camera = shell.video
    const canvas = shell.mirrorMedia!
    await shell.tagNameOf('mirrorMedia').should.equal('canvas')
    const context = canvas.getContext('2d')!
    const drawn: number[][] = []
    const transforms: number[][] = []
    context.drawImage = ((_: unknown, ...numbers: number[]) => void drawn.push(numbers)) as never
    context.setTransform = ((...numbers: number[]) => void transforms.push(numbers)) as never
    const frames = async (count: number) => {
      for (let frame = 0; frame < count; frame++) await new Promise(requestAnimationFrame)
    }

    await frames(2)
    // no loop while the video has no frames
    await the(drawn.length).should.equal(0)
    Object.defineProperty(camera, 'videoWidth', { value: 1280 })
    Object.defineProperty(camera, 'videoHeight', { value: 720 })
    camera.dispatchEvent(new Event('loadedmetadata'))
    await frames(3)
    // it draws while the video has frames (30 times a second at most)
    await the(drawn.length >= 1).should.be.true()
    const crop = mirrorCrop({
      mediaWidth: 1280,
      mediaHeight: 720,
      boxWidth: 382,
      boxHeight: 400,
      strip: 84,
      side: 'right',
    })
    // the edge of the page, at half size
    await the(drawn[0]).should.eql([...crop, 0, 0, 42, 339])
    // turned over
    await the(transforms[0]).should.eql([-1, 0, 0, 1, 42, 0])

    state.backdrop = 'none'
    await settled()
    await the(shell.mirror).should.be.null()
    const count = drawn.length
    await frames(3)
    // the loop stopped
    await the(drawn.length).should.equal(count)
  })

  test('the crop of the mirror is the edge of a cover box, for a strip at each side', async function () {
    const input = { mediaWidth: 1280, mediaHeight: 720, boxWidth: 382, boxHeight: 678, strip: 84 }
    // The video covers the box at 678 / 720: 1205 px wide, 412 px of it off each side.
    const scale = 678 / 720
    const off = (1280 * scale - 382) / 2
    const close = (actual: number[], expected: number[]) =>
      actual.every((value, index) => Math.abs(value - expected[index]!) < 0.001)
    const right = mirrorCrop({ ...input, side: 'right' })
    // the last 84 px
    await the(close(right, [(382 - 84 + off) / scale, 0, 84 / scale, 720])).should.be.true()
    const left = mirrorCrop({ ...input, side: 'left' })
    // the first 84 px
    await the(close(left, [off / scale, 0, 84 / scale, 720])).should.be.true()
  })

  test('with reduced motion there are no springs and no scale', async function () {
    const original = window.matchMedia
    window.matchMedia = ((query: string) =>
      /prefers-reduced-motion/.test(query)
        ? {
            ...original.call(window, query),
            matches: true,
            addEventListener() {},
            removeEventListener() {},
          }
        : original.call(window, query)) as typeof window.matchMedia
    try {
      const state = new State()
      await render(<template><Studio @state={{state}} /></template>)
      const shell = new ShellPage('app')
      await the(shell.reducedMotion).should.be.true()
      state.sheet = true
      await settled()
      const sheet = new ShellSurfaceHarness('new-post')
      await sheet.styleOf('element', 'animation-name').should.equal('jn-shell-fade-in')
      const hidden = shell.shellToolbar.setControls('modal')
      await the(hidden.length).should.equal(0)
      const control = shell.shellToolbar.setControls()[0]!
      await shell.shellToolbar
        .styleOf(control, 'transition-property')
        .should.not.include('transform')
    } finally {
      window.matchMedia = original
    }
  })

  test('nested roots give one rail, and the phone that opens gets floating controls', async function () {
    await render(
      <template>
        <AppShell @name="app" @fullscreen={{true}} as |shell|>
          <shell.Toolbar><RailButton @name="menu" @label="Menu" /></shell.Toolbar>
          <shell.Main>
            <div style="height: 300px">
              <SplitView @name="mail" @toolbar="on" @cookieName={{false}} as |view|>
                <view.Detail>
                  <ShellToolbarItems>
                    <RailGroup @label="Mail" as |g|><g.Button @label="Compose" /></RailGroup>
                    <RailAction @name="send" @label="Send" />
                  </ShellToolbarItems>
                </view.Detail>
              </SplitView>
            </div>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new ShellPage('app')
    // one rail
    await the(ShellToolbarHarness.findAll()).should.have.length(1)
    await the(shell.shellToolbar.setControlNames()).should.eql(['Menu', 'Mail', 'Send'])

    posture.set(P.openPortrait)
    await settled()
    await the(shell.chrome).should.equal('floating')
    await shell.shellToolbar.moved()
    const root = box(shell.element)
    const menu = box(new RailButtonHarness('menu').element)
    const group = box(shell.shellToolbar.setControls()[1]!)
    const action = box(new RailActionHarness('send').element)
    // the menu at the top left
    await the(menu.left < root.left + 40 && menu.top < root.top + 40).should.be.true()
    // the commands in the same row
    await the(near(group.top, menu.top)).should.be.true()
    // and clear of the clock in the corner
    await the(group.right <= root.right - 148 + 1).should.be.true()
    // bottom right
    await the(action.bottom > root.bottom - 60 && action.right > root.right - 40).should.be.true()
    await a11yAudit()
  })
})

module('Integration | components | shell | closed in landscape, turned', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedLandscapeLeft)

  test('the strip at the left: the rail is first, and the page starts after it', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const root = box(shell.element)
    await the(shell.stripSide).should.equal('left')
    // the document is wider by the strip
    await the(near(root.width, 678)).should.be.true()
    await the(near(box(shell.shellToolbar.element).left, root.left)).should.be.true()
    // the page is after the strip
    await the(box(shell.main).left >= root.left + 84 - 1).should.be.true()
    const first = shell.shellToolbar.setControls()[0]!
    // the top for this posture
    await the(near(box(first).top, root.top + 82)).should.be.true()
    // mirrored
    await the(near(box(first).left + box(first).width / 2, root.left + 84 - 36)).should.be.true()
  })
})

module('Integration | components | shell | open in landscape', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.openLandscape)

  test('the rail is in the strip, and the menu button floats at the top left of the page', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    const rail = shell.shellToolbar
    await the(shell.chrome).should.equal('rail')
    await the(shell.posture).should.equal('openLandscape')
    await rail.moved()
    const root = box(shell.element)
    const [lead, group] = rail.setControls().map(box)
    // on the page
    await the(near(lead!.left, root.left + 20) && near(lead!.top, root.top + 24)).should.be.true()
    // the group is the first control of the strip
    await the(near(group!.top, root.top + 124)).should.be.true()
    // on the centre line
    await the(near(group!.left + group!.width / 2, root.left + 867 + 36)).should.be.true()
    // the content fades under the floating button
    await shell.styleOf('main', 'mask-image').should.include('linear-gradient')

    // A touch on the floating button finds it by its rectangle, as one in the strip does.
    const trigger = rail.setControls()[0]!
    const was = trigger.getAttribute('aria-expanded')
    await rail.tap(trigger)
    // the button works
    await the(trigger.getAttribute('aria-expanded')).should.not.equal(was)
  })
})

module('Integration | components | shell | a desktop', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.desktop)

  test('nothing floats: the controls are in place, with their names', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new ShellPage('app')
    await the(shell.chrome).should.equal('bar')
    await the(shell.hasShellToolbar).should.be.false()
    await the(shell.isFullscreen).should.be.false()
    const newPost = new RailGroupHarness('post').command('New post')
    // in place
    await the(shell.main.contains(newPost)).should.be.true()
    // the name shows
    await the(box(shell.labelOf(newPost)).width > 20).should.be.true()

    await new RailActionHarness('camera').press()
    const modal = new ShellSurfaceHarness('camera')
    // its set is in it
    await the(modal.element.contains(new RailButtonHarness('back').element)).should.be.true()
    // in a row of the surface, which does not float
    const row = modal.element.querySelector('[data-jn-shell-surface-bar]')!
    await the(row.hasAttribute('data-jn-shell-toolbar')).should.be.false()
    await a11yAudit()
    await escape()
    await the(state.modal).should.be.false()
  })
})

module('Integration | components | shell | an installed phone with no strip', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.phoneInstalled)

  test('the set of a modal floats in the modal', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    await the(new ShellPage('app').chrome).should.equal('floating')
    await new RailActionHarness('camera').press()
    const row = new ShellSurfaceHarness('camera').element.querySelector(
      '[data-jn-shell-surface-bar]',
    )!
    await the(row.getAttribute('data-chrome')).should.equal('floating')
    await the(row.contains(new RailButtonHarness('back').element)).should.be.true()
  })
})

module('Integration | components | shell | boot', function (hooks) {
  setupRenderingTest(hooks)

  test('the viewport value and the head script', async function () {
    await the(SHELL_VIEWPORT).should.equal(
      'width=device-width, initial-scale=1, minimum-scale=1, shrink-to-fit=no, viewport-fit=cover',
    )
    const root = document.documentElement.style
    try {
      new Function(SHELL_HEAD_SCRIPT)()
      // no strip in a tab
      await the(root.getPropertyValue('--jn-shell-strip')).should.equal('0px')
    } finally {
      for (const name of ['strip', 'page-width', 'height'])
        root.removeProperty(`--jn-shell-${name}`)
    }
  })
})
