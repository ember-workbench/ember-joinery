import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, render, settled, triggerKeyEvent, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { modifier } from 'ember-modifier'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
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
  type AppShellRailBackdrop,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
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
} from '@ember-joinery/test-support'
import { mirrorCrop } from '@ember-joinery/primitives/shell'

/** Runs `work` with the element when it comes into the document. */
const didInsert = modifier(
  (element: HTMLVideoElement, [work]: [(element: HTMLVideoElement) => void]) => work(element),
)

/**
 * The box of an element in CSS pixels. The test container is drawn at half size, so a
 * rectangle of the screen is not in the pixels of the layout.
 */
const box = (element: Element) => {
  const container = document.getElementById('ember-testing')!
  const scale = container.getBoundingClientRect().width / container.offsetWidth
  const { left, top, right, bottom, width, height } = element.getBoundingClientRect()
  const [l, t, r, b, w, h] = [left, top, right, bottom, width, height].map(n => n / scale)
  return { left: l!, top: t!, right: r!, bottom: b!, width: w!, height: h! }
}
const near = (a: number, b: number) => Math.abs(a - b) < 1.5
/** The name of each control: its own, that of its tab list, or its text. */
const names = (elements: HTMLElement[]) =>
  elements.map(
    element =>
      element.getAttribute('aria-label') ??
      element.querySelector('[role="tablist"]')?.getAttribute('aria-label') ??
      (element.textContent ?? '').trim(),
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

  test('the rail is in the strip, on the centre line, and the page stops at it', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar
    assert.strictEqual(shell.chrome, 'rail')
    assert.strictEqual(shell.posture, 'closedPortrait')
    assert.strictEqual(shell.stripSide, 'right')
    assert.true(shell.isFullscreen, 'the content scrolls in its own box')
    assert.strictEqual(rail.chrome, 'rail')

    const root = box(shell.element)
    assert.ok(near(root.width, 466) && near(root.height, 678), 'the size comes from the posture')
    assert.ok(near(box(rail.element).left, root.left + 382), 'the rail starts at the page edge')
    assert.ok(near(box(rail.element).width, 84), 'and is the strip')
    assert.ok(box(shell.main).right <= root.left + 382 + 1, 'the content stays in the page')
    assert.strictEqual(getComputedStyle(rail.element).position, 'absolute', 'in the document')

    const first = rail.setControls()[0]!
    assert.ok(near(box(first).top, root.top + 174), 'the first button is under the clock')
    assert.ok(
      near(box(first).left + box(first).width / 2, root.left + 382 + 36),
      'on the centre line of the clock',
    )
    const action = new RailActionHarness('camera').element
    assert.ok(near(box(action).bottom, root.bottom - 25), 'the main action ends over the bottom')
    assert.ok(near(box(action).width, 56), 'and is larger')
    assert.ok(near(box(first).width, 48))
    await a11yAudit()
  })

  test('the rail moves down for the island while the app captures', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const top = () => box(shell.shellToolbar.setControls()[0]!).top - box(shell.element).top
    await click('button:not([data-slot])')
    assert.ok(near(top(), 174 + 52), 'room for the larger island')
    await click(shell.main.querySelectorAll('button')[1]!)
    assert.ok(near(top(), 174))
  })

  test('the page actions, the tabs and the main action are the main set', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    assert.strictEqual(rail.railSet, 'main')
    assert.deepEqual(names(rail.setControls()), [
      'Toggle Sidebar',
      'Post',
      'Sections',
      'New at a cafe',
    ])
    assert.deepEqual(new RailGroupHarness('post').commands, ['New post', 'Preview', 'More'])
    assert.dom(new AppShellHarness('app').main).doesNotIncludeText('New post')

    const tabs = new RailTabsHarness('sections')
    assert.strictEqual(tabs.selected, 'Posts')
    await tabs.select('Cafes')
    assert.strictEqual(state.tab, 'cafes')
    assert.strictEqual(tabs.selected, 'Cafes')
    await a11yAudit()
  })

  test('a touch in the strip activates the control under it', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const newPost = new RailGroupHarness('post').element.querySelector('button')!
    await rail.tap(newPost, { drag: 40 })
    assert.false(state.sheet, 'a drag is not a tap')
    await rail.tap(newPost)
    assert.true(state.sheet, 'the tap found New post by its rectangle')
    assert.true(new ShellSurfaceHarness('new-post').isOpen)
  })

  test('a drag that starts in the strip does not pull the document', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const drag = (target: Element) => {
      const event = new Event('touchmove', { bubbles: true, cancelable: true })
      target.dispatchEvent(event)
      return event.defaultPrevented
    }
    assert.true(drag(document.documentElement), 'a touch in the strip has <html> as its target')
    assert.false(drag(new AppShellHarness('app').main), 'the content scrolls as usual')
  })

  test('a sheet covers the page only, and the rail stays and works', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const trigger = new RailGroupHarness('post').element.querySelector('button')!
    await click(trigger)
    const sheet = new ShellSurfaceHarness('new-post')
    assert.strictEqual(sheet.kind, 'sheet')
    assert.strictEqual(sheet.label, 'New post')
    await sheet.grown()
    assert.dom(sheet.element).hasAttribute('role', 'dialog')
    assert.true(sheet.hasFocus, 'focus moves in')
    assert.ok(box(sheet.element).right <= box(shell.element).left + 382 + 1, 'the page only')
    assert.strictEqual(shell.shellToolbar.railSet, 'main', 'the rail keeps the set of the page')
    assert.true(shell.main.inert, 'the page under it is inert')
    assert.false(shell.shellToolbar.element.inert, 'the rail is not')
    await a11yAudit()

    await escape()
    assert.false(state.sheet, 'Escape closes it through the machine')
    assert.false(sheet.exists)
    assert.false(shell.main.inert)
    assert.strictEqual(document.activeElement, trigger, 'focus goes back')
  })

  test('a take-over covers the whole screen, with no rail and its text in the page', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    state.takeOver = true
    await settled()
    const takeOver = new ShellSurfaceHarness('preview')
    assert.strictEqual(takeOver.kind, 'takeOver')
    await takeOver.grown()
    assert.ok(near(box(takeOver.element).width, 466), 'the strip too')
    assert.ok(near(box(takeOver.inner).width, 382), 'the text stays in the page')
    assert.strictEqual(shell.shellToolbar.railSet, 'none')
    assert.dom(takeOver.element).hasAttribute('aria-modal', 'true')
    await a11yAudit()
    await click(takeOver.element.querySelector('button')!)
    assert.false(state.takeOver, 'its own button closes it')
    assert.strictEqual(shell.shellToolbar.railSet, 'main')
  })

  test('a modal has its own set in the rail', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await new RailActionHarness('camera').press()
    const modal = new ShellSurfaceHarness('camera')
    assert.strictEqual(modal.kind, 'modal')
    await modal.grown()
    assert.ok(near(box(modal.element).width, 466), 'the whole screen')
    assert.strictEqual(rail.railSet, 'modal')
    assert.deepEqual(names(rail.setControls()), ['Back', 'Lens', 'Shutter'])
    await a11yAudit()
    await new RailButtonHarness('back').press()
    assert.false(state.modal)
    assert.strictEqual(rail.railSet, 'main')
  })

  test('the sidebar is the menu of the shell, and its button stays in place', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar
    const sidebar = new SidebarHarness('nav')
    assert.dom(shell.element).doesNotIncludeText('All posts', 'closed')
    await click(rail.setControls()[0]!)

    const menu = new ShellSurfaceHarness({ within: shell })
    assert.strictEqual(menu.kind, 'menu')
    assert.dom(menu.element).includesText('All posts')
    assert.ok(near(box(menu.element).width, 466), 'full bleed, under the rail')
    assert.ok(near(box(menu.inner).width, 382), 'its rows stay in the page')
    assert.strictEqual(rail.railSet, 'menu')
    const [toggle] = rail.setControls()
    assert.dom(toggle).hasAttribute('aria-expanded', 'true')
    assert.strictEqual(rail.kept.length, 2, 'the menu button of each set')
    assert.true(rail.kept.includes(toggle!), 'stays where it is')
    assert.true(sidebar.exists)
    await a11yAudit()

    await click(toggle!)
    assert.false(menu.exists, 'the same button closes it')
    assert.strictEqual(rail.railSet, 'main')
  })

  test('Escape goes back one level: context menu, modal, menu', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await click(rail.setControls()[0]!)
    state.modal = true
    await settled()
    assert.strictEqual(rail.railSet, 'modal')
    const lens = new RailGroupHarness('lens')
    await lens.toggleMenu()
    assert.true(lens.isMenuOpen)

    await escape()
    assert.false(lens.isMenuOpen, 'the context menu first')
    assert.true(state.modal)
    await escape()
    assert.false(state.modal, 'then the modal')
    assert.strictEqual(rail.railSet, 'menu')
    await escape()
    assert.strictEqual(rail.railSet, 'main', 'then the menu')
  })

  test("a context menu lists its group's other commands first", async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    const items = Array.from(document.querySelectorAll<HTMLElement>('[role="menuitem"]'))
    assert.deepEqual(names(items), ['New post', 'Preview', 'Pin'])
    await a11yAudit()
    await click(items[2]!)
    assert.deepEqual(state.picked, ['pin'])
    assert.false(post.isMenuOpen, 'a pick closes it')

    await post.toggleMenu()
    await click(document.querySelector<HTMLElement>('[role="menuitem"]')!)
    assert.true(state.sheet, 'a row of the group runs that command')
  })

  test('a group with no push is directly under the lead controls, and the tabs start the bottom part', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await rail.moved()
    const [lead, group, tabs, action] = rail.setControls().map(box)
    assert.ok(near(group!.top, lead!.bottom + 12), 'the group is 12 px under the menu button')
    assert.ok(near(tabs!.bottom, action!.top - 12), 'the tabs are 12 px over the main action')
    assert.ok(tabs!.top - group!.bottom > 12, 'the free room is between the group and the tabs')
  })

  test('ShellMenuItems give the menu set its controls, after the trigger', async function (assert) {
    const state = new State()
    state.menuItems = true
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar
    assert.deepEqual(names(rail.setControls('main')).at(-1), 'New at a cafe')
    assert.false(shell.main.contains(new RailButtonHarness('settings').element), 'not in place')
    await rail.moved()
    const mainAction = box(new RailActionHarness('camera').element)

    await click(rail.setControls()[0]!)
    assert.strictEqual(rail.railSet, 'menu')
    assert.deepEqual(names(rail.setControls()), [
      'Toggle Sidebar',
      'Settings',
      'Search',
      'New at a cafe',
    ])
    const menuAction = new RailActionHarness('menu-camera')
    assert.true(menuAction.isKept, 'the main action of the menu set does not animate again')
    assert.true(new RailActionHarness('camera').isKept, 'and that of the page does not')
    assert.false(new RailButtonHarness('settings').isKept, 'a control of the menu only does')
    await rail.moved()
    const kept = box(menuAction.element)
    assert.ok(near(kept.top, mainAction.top) && near(kept.left, mainAction.left), 'same place')
    const search = box(new RailButtonHarness('search').element)
    assert.ok(near(search.bottom, kept.top - 12), 'push starts the bottom part of the menu set')
    await a11yAudit()

    await menuAction.press()
    assert.true(state.modal, 'a control of the menu set works')
  })

  test('ShellMenuItems render nothing when the menu is not a surface of the shell', async function (assert) {
    const state = new State()
    state.menuItems = true
    await render(<template><Studio @state={{state}} /></template>)
    assert.true(new RailButtonHarness('settings').exists)
    posture.set(P.openLandscape)
    await settled()
    assert.false(new RailButtonHarness('settings').exists, 'open: the menu is a column')
    posture.set(P.phone)
    await settled()
    assert.false(new RailButtonHarness('settings').exists, 'no strip: no menu set')
  })

  test('a main action with no push stays in its place in the order, at the top', async function (assert) {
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
    const shell = box(new AppShellHarness('app').element)
    const action = box(new RailActionHarness('top').element)
    assert.ok(near(action.top - shell.top, 174), 'at the top of the rail')
    const tabs = box(new RailTabsHarness().element)
    assert.ok(near(shell.bottom - tabs.bottom, 25), 'the tabs are at the bottom')
  })

  test('ShellModalItems give the rail set of a modal its controls, from in the modal', async function (assert) {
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
    assert.strictEqual(rail.railSet, 'modal')
    assert.deepEqual(
      rail.setControls('modal').map(control => control.getAttribute('data-test-jn-name')),
      ['back', 'shutter'],
    )
    await new RailButtonHarness('back').press()
    assert.false(state.modal, 'a control of the set works')

    posture.set(P.phone)
    state.modal = true
    await settled()
    assert.false(new RailButtonHarness('back').exists, 'no strip: nothing, the modal has its own')
  })

  test('the scroll fade marks the shell, for the fade of the content at its edges', async function (assert) {
    await render(
      <template>
        <AppShell @name="app" @scrollFade={{true}} as |shell|>
          <shell.Main><p style="height: 2000px">Posts</p></shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    assert.dom(shell.element).hasAttribute('data-scroll-fade')
    assert.notStrictEqual(getComputedStyle(shell.main).maskImage, 'none', 'the content fades')
  })

  test('a touch changes the attributes that drive the motion', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const action = new RailActionHarness('camera').element
    const { left, top, width, height } = action.getBoundingClientRect()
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
    assert.dom(action).hasAttribute('data-down', '', 'down under the finger')
    await waitUntil(() => new DOMMatrix(getComputedStyle(action).transform).a < 0.95)
    assert.ok(true, 'it gets small on a transition')
    touch('pointerup', document.documentElement)
    await settled()
    assert.dom(action).doesNotHaveAttribute('data-down')
    assert.true(state.modal)
    assert.strictEqual(rail.railSet, 'modal', 'data-on moved to the set of the modal')
    assert.strictEqual(new ShellSurfaceHarness('camera').element.dataset['state'], 'open')
    assert.ok(
      getComputedStyle(action).getPropertyValue('--jn-spring-bouncy').startsWith('linear('),
      'the spring token is defined',
    )
  })

  test('a context menu is in the document, in the place of its group', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const post = new RailGroupHarness('post')
    await shell.shellToolbar.moved()
    const group = box(post.element)
    await post.toggleMenu()
    assert.true(post.isMenuOpen)
    assert.strictEqual(shell.element.dataset['overlay'], 'contextMenu', 'the machine knows it')
    const menu = post.menu!
    assert.dom(menu).hasAttribute('role', 'menu')
    assert.true(shell.element.contains(menu), 'in the document of the shell')
    assert.false(menu.matches(':popover-open'), 'not in the top layer')
    await Promise.all(menu.getAnimations().map(animation => animation.finished))
    const at = box(menu)
    assert.ok(near(at.width, 250), 'its own width')
    assert.ok(near(at.top, group.top), 'the top of its group')
    assert.ok(near(at.right, group.right), 'the outer edge of its group: it grows into the page')
    assert.strictEqual(getComputedStyle(post.element).visibility, 'hidden', 'the group is gone')
    assert.true(menu.contains(document.activeElement), 'focus is in it')
    assert.ok(
      Number(getComputedStyle(menu.parentElement!).zIndex) >
        Number(getComputedStyle(new RailActionHarness('camera').element).zIndex),
      'over the controls of the rail',
    )

    await triggerKeyEvent(document.activeElement!, 'keydown', 'ArrowDown')
    assert.dom(document.activeElement).hasText('Preview', 'the arrow keys move in it')
    await a11yAudit()
    await escape()
    assert.false(post.isMenuOpen)
    assert.strictEqual(post.menu, null)
    assert.strictEqual(getComputedStyle(post.element).visibility, 'visible', 'the group is back')
    assert.false(state.sheet, 'Escape runs no command')
  })

  test('a press outside a context menu closes it and does nothing more', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    await rail.tap(new RailActionHarness('camera').element)
    assert.false(post.isMenuOpen, 'closed')
    assert.false(state.modal, 'the control under the finger did not run')
  })

  test('the mirror of a take-over shows a video that plays in it', async function (assert) {
    const state = new State()
    const camera = new FakeCamera()
    try {
      await render(<template><Viewfinder @state={{state}} @play={{camera.play}} /></template>)
      const shell = new AppShellHarness('app')
      state.takeOver = true
      await settled()
      const takeOver = new ShellSurfaceHarness('camera')
      await takeOver.grown()
      assert.strictEqual(shell.railBackdrop, 'mirror')
      assert.dom(shell.mirrorCopy).includesText('Step 1', 'the content of a step with no video')
      const stack = takeOver.element.parentElement!
      assert.ok(
        Number(getComputedStyle(shell.mirror!).zIndex) > Number(getComputedStyle(stack).zIndex),
        'the mirror is over the background of the take-over',
      )

      // The video comes later, as a camera does.
      state.modal = true
      await settled()
      await waitUntil(() => (shell.mirrorMedia?.width ?? 0) > 0, { timeout: 4000 })
      const canvas = shell.mirrorMedia!
      const at = box(canvas)
      assert.ok(near(at.left, box(shell.element).left + 382), 'in the strip')
      assert.ok(near(at.width, 84) && near(at.height, 678), 'it fills the strip')
      await waitUntil(() => redOf(canvas) > 200, { timeout: 4000 })
      assert.ok(true, 'its pixels are the picture of the video')
    } finally {
      camera.stop()
    }
  })

  test('the mirror shows the video of a take-over that is open from the start', async function (assert) {
    const state = new State()
    state.takeOver = true
    state.modal = true
    const camera = new FakeCamera()
    try {
      await render(<template><Viewfinder @state={{state}} @play={{camera.play}} /></template>)
      const shell = new AppShellHarness('app')
      await waitUntil(() => (shell.mirrorMedia?.width ?? 0) > 0, { timeout: 4000 })
      await waitUntil(() => redOf(shell.mirrorMedia!) > 200, { timeout: 4000 })
      assert.ok(true, 'the strip shows the picture of the video')
    } finally {
      camera.stop()
    }
  })

  test('the splash covers the whole screen until the app is ready', async function (assert) {
    const state = new State()
    state.ready = false
    await render(<template><Studio @state={{state}} /></template>)
    const splash = new ShellSplashHarness()
    assert.true(splash.exists)
    assert.ok(near(box(splash.element).width, 466), 'the strip too')
    await a11yAudit()
    state.ready = true
    await settled()
    assert.false(splash.exists)
  })

  test('the mirror backdrop is a copy of the content in the strip, and a surface can make its own choice', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    assert.strictEqual(shell.railBackdrop, 'none')
    assert.strictEqual(shell.mirror, null, 'no copy with no mirror')
    assert.strictEqual(
      getComputedStyle(shell.shellToolbar.element, '::before').backdropFilter,
      'none',
    )

    state.backdrop = 'mirror'
    await settled()
    assert.strictEqual(shell.railBackdrop, 'mirror')
    const mirror = shell.mirror!
    assert.true(mirror.inert, 'inert')
    assert.dom(mirror).hasAttribute('aria-hidden', 'true')
    assert.strictEqual(getComputedStyle(mirror).pointerEvents, 'none')
    assert.ok(near(box(mirror).left, box(shell.element).left + 382), 'in the strip')
    assert.ok(shell.main.compareDocumentPosition(mirror) & Node.DOCUMENT_POSITION_FOLLOWING)
    assert.dom(shell.mirrorCopy).includesText('Posts', 'the content, again')
    assert.strictEqual(
      mirror.querySelectorAll('[tabindex], [name], [data-test-jn], [data-jn-rail-button]').length,
      0,
      'nothing in it is active or found by a harness',
    )
    assert.ok(
      getComputedStyle(shell.shellToolbar.element, '::before').backdropFilter.includes('blur'),
    )

    state.backdrop = 'none'
    state.takeOver = true
    await settled()
    assert.strictEqual(new ShellSurfaceHarness('preview').railBackdrop, 'mirror')
    assert.strictEqual(shell.railBackdrop, 'mirror', 'the surface on top decides')
    assert.dom(shell.mirrorCopy).includesText('Done', 'the mirror shows what is on top')
    state.takeOver = false
    await settled()
    assert.strictEqual(shell.railBackdrop, 'none')
    assert.strictEqual(shell.mirror, null, 'the copy is gone')
  })

  test('a mirror source by selector is found when it comes into the content later', async function (assert) {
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
    const shell = new AppShellHarness('app')
    assert.strictEqual(shell.mirrorMedia, null, 'no video yet: no canvas')
    assert.dom(shell.mirrorCopy).includesText('Posts', 'the content in its place')

    rows.count = 41
    await settled()
    await waitUntil(() => shell.mirrorMedia !== null)
    assert.ok(true, 'the video is drawn in a canvas when it comes')

    rows.count = 40
    await settled()
    await waitUntil(() => shell.mirrorMedia === null)
    assert.dom(shell.mirrorCopy).includesText('Posts', 'and the content again when it goes')
  })

  test('the mirror lays out as the content does, follows its scroll, and is made again after a change', async function (assert) {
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
    const shell = new AppShellHarness('app')
    const copy = shell.mirrorCopy!
    const hidden = copy.querySelector('#only-desktop')!
    assert.strictEqual(
      getComputedStyle(hidden).display,
      'none',
      'a part hidden by its id stays hidden',
    )
    assert.strictEqual(
      copy.scrollHeight,
      shell.main.scrollHeight,
      'the copy is as tall as the content',
    )
    assert
      .dom('input', copy)
      .doesNotHaveAttribute('name', 'a form in it does not submit a second time')

    shell.main.scrollTop = 300
    await waitUntil(() => new DOMMatrix(getComputedStyle(copy).transform).m42 === -300)
    assert.ok(true, 'the copy moves with the scroll of the content')

    rows.count = 41
    await settled()
    assert.dom(copy).doesNotIncludeText('Post 41', 'not at once')
    await waitUntil(() => copy.textContent.includes('Post 41'), { timeout: 2000 })
    assert.strictEqual(copy.scrollHeight, shell.main.scrollHeight)
    // The mirror has each id of the content a second time, so that it lays out the same. It is
    // inert and hidden, so the audit does not look in it.
    await a11yAudit({
      include: [['#ember-testing-container']],
      exclude: [['[data-jn-shell-mirror]']],
    })
  })

  test('the edge of a video is drawn in the mirror, turned over, until the mirror goes', async function (assert) {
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
    const shell = new AppShellHarness('app')
    const camera = shell.main.querySelector('video')!
    const canvas = shell.mirrorMedia!
    assert.dom(canvas).hasTagName('canvas')
    const context = canvas.getContext('2d')!
    const drawn: number[][] = []
    const transforms: number[][] = []
    context.drawImage = ((_: unknown, ...numbers: number[]) => void drawn.push(numbers)) as never
    context.setTransform = ((...numbers: number[]) => void transforms.push(numbers)) as never
    const frames = async (count: number) => {
      for (let frame = 0; frame < count; frame++) await new Promise(requestAnimationFrame)
    }

    await frames(2)
    assert.strictEqual(drawn.length, 0, 'no loop while the video has no frames')
    Object.defineProperty(camera, 'videoWidth', { value: 1280 })
    Object.defineProperty(camera, 'videoHeight', { value: 720 })
    camera.dispatchEvent(new Event('loadedmetadata'))
    await frames(3)
    assert.ok(drawn.length >= 3, 'a frame each animation frame')
    const crop = mirrorCrop({
      mediaWidth: 1280,
      mediaHeight: 720,
      boxWidth: 382,
      boxHeight: 400,
      strip: 84,
      side: 'right',
    })
    assert.deepEqual(drawn[0], [...crop, 0, 0, 42, 339], 'the edge of the page, at half size')
    assert.deepEqual(transforms[0], [-1, 0, 0, 1, 42, 0], 'turned over')

    state.backdrop = 'none'
    await settled()
    assert.strictEqual(shell.mirror, null)
    const count = drawn.length
    await frames(3)
    assert.strictEqual(drawn.length, count, 'the loop stopped')
  })

  test('the crop of the mirror is the edge of a cover box, for a strip at each side', function (assert) {
    const input = { mediaWidth: 1280, mediaHeight: 720, boxWidth: 382, boxHeight: 678, strip: 84 }
    // The video covers the box at 678 / 720: 1205 px wide, 412 px of it off each side.
    const scale = 678 / 720
    const off = (1280 * scale - 382) / 2
    const close = (actual: number[], expected: number[]) =>
      actual.every((value, index) => Math.abs(value - expected[index]!) < 0.001)
    const right = mirrorCrop({ ...input, side: 'right' })
    assert.true(close(right, [(382 - 84 + off) / scale, 0, 84 / scale, 720]), 'the last 84 px')
    const left = mirrorCrop({ ...input, side: 'left' })
    assert.true(close(left, [off / scale, 0, 84 / scale, 720]), 'the first 84 px')
  })

  test('with reduced motion there are no springs and no scale', async function (assert) {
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
      const shell = new AppShellHarness('app')
      assert.true(shell.reducedMotion)
      state.sheet = true
      await settled()
      const sheet = new ShellSurfaceHarness('new-post')
      assert.strictEqual(getComputedStyle(sheet.element).animationName, 'jn-shell-fade-in')
      const hidden = shell.shellToolbar.setControls('modal')
      assert.strictEqual(hidden.length, 0)
      const control = shell.shellToolbar.setControls()[0]!
      assert.notOk(getComputedStyle(control).transitionProperty.includes('transform'))
    } finally {
      window.matchMedia = original
    }
  })

  test('nested roots give one rail, and the phone that opens gets floating controls', async function (assert) {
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
    const shell = new AppShellHarness('app')
    assert.strictEqual(document.querySelectorAll('[data-jn-shell-toolbar]').length, 1, 'one rail')
    assert.deepEqual(names(shell.shellToolbar.setControls()), ['Menu', 'Mail', 'Send'])

    posture.set(P.openPortrait)
    await settled()
    assert.strictEqual(shell.chrome, 'floating')
    await shell.shellToolbar.moved()
    const root = box(shell.element)
    const menu = box(new RailButtonHarness('menu').element)
    const group = box(shell.shellToolbar.setControls()[1]!)
    const action = box(new RailActionHarness('send').element)
    assert.ok(menu.left < root.left + 40 && menu.top < root.top + 40, 'the menu at the top left')
    assert.ok(near(group.top, menu.top), 'the commands in the same row')
    assert.ok(group.right <= root.right - 148 + 1, 'and clear of the clock in the corner')
    assert.ok(action.bottom > root.bottom - 60 && action.right > root.right - 40, 'bottom right')
    await a11yAudit()
  })
})

module('Integration | components | shell | closed in landscape, turned', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedLandscapeLeft)

  test('the strip at the left: the rail is first, and the page starts after it', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const root = box(shell.element)
    assert.strictEqual(shell.stripSide, 'left')
    assert.ok(near(root.width, 678), 'the document is wider by the strip')
    assert.ok(near(box(shell.shellToolbar.element).left, root.left))
    assert.ok(box(shell.main).left >= root.left + 84 - 1, 'the page is after the strip')
    const first = shell.shellToolbar.setControls()[0]!
    assert.ok(near(box(first).top, root.top + 82), 'the top for this posture')
    assert.ok(near(box(first).left + box(first).width / 2, root.left + 84 - 36), 'mirrored')
  })
})

module('Integration | components | shell | open in landscape', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.openLandscape)

  test('the rail is in the strip, and the menu button floats at the top left of the page', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar
    assert.strictEqual(shell.chrome, 'rail')
    assert.strictEqual(shell.posture, 'openLandscape')
    await rail.moved()
    const root = box(shell.element)
    const [lead, group] = rail.setControls().map(box)
    assert.ok(near(lead!.left, root.left + 20) && near(lead!.top, root.top + 24), 'on the page')
    assert.ok(near(group!.top, root.top + 124), 'the group is the first control of the strip')
    assert.ok(near(group!.left + group!.width / 2, root.left + 867 + 36), 'on the centre line')
    assert.ok(
      getComputedStyle(shell.main).maskImage.includes('linear-gradient'),
      'the content fades under the floating button',
    )

    // A touch on the floating button finds it by its rectangle, as one in the strip does.
    const trigger = rail.setControls()[0]!
    const was = trigger.getAttribute('aria-expanded')
    await rail.tap(trigger)
    assert.notStrictEqual(trigger.getAttribute('aria-expanded'), was, 'the button works')
  })
})

module('Integration | components | shell | a desktop', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.desktop)

  test('nothing floats: the controls are in place, with their names', async function (assert) {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new AppShellHarness('app')
    assert.strictEqual(shell.chrome, 'bar')
    assert.false(shell.hasShellToolbar)
    assert.false(shell.isFullscreen)
    const newPost = new RailGroupHarness('post').element.querySelector('button')!
    assert.true(shell.main.contains(newPost), 'in place')
    const label = newPost.querySelector('[data-jn-rail-label]')!
    assert.ok(box(label).width > 20, 'the name shows')

    await new RailActionHarness('camera').press()
    const modal = new ShellSurfaceHarness('camera')
    assert.true(modal.element.contains(new RailButtonHarness('back').element), 'its set is in it')
    await a11yAudit()
    await escape()
    assert.false(state.modal)
  })
})

module('Integration | components | shell | boot', function (hooks) {
  setupRenderingTest(hooks)

  test('the viewport value and the head script', function (assert) {
    assert.strictEqual(
      SHELL_VIEWPORT,
      'width=device-width, initial-scale=1, minimum-scale=1, shrink-to-fit=no, viewport-fit=cover',
    )
    const root = document.documentElement.style
    try {
      new Function(SHELL_HEAD_SCRIPT)()
      assert.strictEqual(root.getPropertyValue('--jn-shell-strip'), '0px', 'no strip in a tab')
    } finally {
      for (const name of ['strip', 'page-width', 'height'])
        root.removeProperty(`--jn-shell-${name}`)
    }
  })
})
