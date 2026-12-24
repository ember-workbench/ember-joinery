import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShell,
  RailAction,
  RailButton,
  RailGroup,
  RailTabs,
  ShellToolbarItems,
  type AppShellRailBackdrop,
} from '@ember-joinery/ember'
import {
  POSTURE_INPUTS as P,
  RailActionHarness,
  RailGroupHarness,
  RailTabsHarness,
  ShellSurfaceHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import { ShellPage, cssBox as box, near } from 'test-app/tests/helpers/harnesses/components/shell'

type Flag = 'menu' | 'sheet' | 'modal'

class State {
  @tracked menu = false
  @tracked sheet = false
  @tracked modal = false
  @tracked tab = 'posts'
  @tracked rows = 3
  @tracked backdrop: AppShellRailBackdrop = 'none'

  set = (flag: Flag, open: boolean): void => {
    this[flag] = open
  }
  setTab = (tab: string): void => {
    this.tab = tab
  }
}

const list = (count: number) => Array.from({ length: count }, (_, index) => index + 1)

/** A studio with a long page, a bar that stays at its top, three tabs and three surfaces. */
const Studio: TOC<{ Args: { state: State } }> = <template>
  <AppShell
    @name="app"
    @fullscreen={{true}}
    @scrollFade={{true}}
    @railBackdrop={{@state.backdrop}}
    as |shell|
  >
    <shell.Toolbar>
      <RailButton @name="menu" @label="Menu" {{on "click" (fn @state.set "menu" true)}} />
    </shell.Toolbar>
    <shell.Main>
      <div class="top-bar" style="position: sticky; top: 0; z-index: 2">Posts of the week</div>
      {{#each (list @state.rows) as |row|}}<p style="height: 400px">Post {{row}}</p>{{/each}}
      <ShellToolbarItems>
        <RailGroup @name="post" @label="Post" as |group|>
          <group.Button @label="New post" {{on "click" (fn @state.set "sheet" true)}} />
          <group.Menu @label="More" as |menu|><menu.Item>Pin</menu.Item></group.Menu>
        </RailGroup>
        <RailTabs
          @name="sections"
          @label="Sections"
          @value={{@state.tab}}
          @onValueChange={{@state.setTab}}
          as |tabs|
        >
          <tabs.Tab @value="posts" @label="Posts" />
          <tabs.Tab @value="calendar" @label="Calendar" />
          <tabs.Tab @value="cafes" @label="Cafes" />
        </RailTabs>
        <RailAction @name="camera" @label="Camera" {{on "click" (fn @state.set "modal" true)}} />
      </ShellToolbarItems>
    </shell.Main>
    <shell.Menu
      @name="menu"
      @label="Studio"
      @forceMount={{true}}
      @open={{@state.menu}}
      @onOpenChange={{fn @state.set "menu"}}
      as |menu|
    >
      <button type="button" class="kept-menu" {{on "click" menu.close}}>Close the menu</button>
    </shell.Menu>
    <shell.Sheet
      @name="new-post"
      @label="New post"
      @open={{@state.sheet}}
      @onOpenChange={{fn @state.set "sheet"}}
    >
      <button type="button">Save the post</button>
    </shell.Sheet>
    <shell.Modal
      @name="capture"
      @label="Camera"
      @forceMount={{true}}
      @open={{@state.modal}}
      @onOpenChange={{fn @state.set "modal"}}
    >
      <:rail as |modal|>
        <RailButton @name="close" @label="Close" {{on "click" modal.close}} />
        <RailAction @name="shutter" @label="Shutter" />
      </:rail>
      <:default><p class="kept-modal">The camera</p></:default>
    </shell.Modal>
  </AppShell>
</template>

/** The properties that make the browser do a layout on each frame of a motion. */
const LAYOUT = /^(top|right|bottom|left|inset|width|height|margin|padding|border)/

const layoutOf = (properties: string[]) => properties.filter(name => LAYOUT.test(name))

/** The studio of this file: what stays rendered, and the pieces that the fades need. */
class StudioPage extends ShellPage {
  /** What a surface that stays rendered holds, also while the surface is closed. */
  kept(surface: 'menu' | 'modal'): HTMLElement | null {
    return this.element.querySelector<HTMLElement>(`.kept-${surface}`)
  }

  /** Whether the kept content of a surface shows. */
  showsKept(surface: 'menu' | 'modal'): boolean {
    const kept = this.kept(surface)
    return kept !== null && getComputedStyle(kept).visibility === 'visible'
  }

  /** The first child of the copy in the mirror: a new one after each new copy. */
  get mirrorFirst(): Element | null {
    return this.mirrorCopy?.firstElementChild ?? null
  }

  /** Changes an attribute of the bar, as focus on a part of the content does. */
  focusMark(name: string): void {
    this.main.querySelector('.top-bar')!.setAttribute(name, '')
  }
}

const pause = (time: number) => new Promise(done => setTimeout(done, time))

module('Integration | components | shell motion | closed in portrait', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('a sheet has its final box from the first frame, and grows from its button with clip-path', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new StudioPage('app')
    const post = new RailGroupHarness('post')
    const button = box(post.command('New post'))
    await post.run('New post')
    const sheet = new ShellSurfaceHarness('new-post')
    const root = box(shell.element)
    // No wait for the motion: the box is the final one now.
    await the(near(box(sheet.element).top, root.top + 64)).should.be.true()
    await the(near(box(sheet.element).width, 382)).should.be.true()
    await the(near(box(sheet.element).bottom, root.bottom + 28)).should.be.true()
    // it grows with clip-path
    await the(sheet.animatedProperties.includes('clip-path')).should.be.true()
    // no property of the layout animates
    await the(layoutOf(sheet.animatedProperties)).should.eql([])
    // from the circle of its button
    const origin = sheet.origin!
    await the(near(origin.x, button.left + button.width / 2 - root.left)).should.be.true()
    await the(near(origin.y, button.top + button.height / 2 - root.top)).should.be.true()
    await the(near(origin.radius, Math.min(button.width, button.height) / 2)).should.be.true()
    await sheet.grown()
    await a11yAudit()
  })

  test('a modal that stays rendered opens and closes with no new element', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new StudioPage('app')
    const modal = new ShellSurfaceHarness('capture')
    const kept = shell.kept('modal')
    // rendered while closed
    await the(kept).should.not.be.null()
    // hidden, and no surface for a harness
    await the(shell.showsKept('modal')).should.be.false()
    await the(modal.exists).should.be.false()
    // the menu of this studio stays rendered too
    await the(shell.kept('menu')).should.not.be.null()
    await the(shell.showsKept('menu')).should.be.false()
    await a11yAudit()

    await new RailActionHarness('camera').press()
    await the(modal.isOpen).should.be.true()
    // the same element
    await the(shell.kept('modal') === kept).should.be.true()
    await the(shell.showsKept('modal')).should.be.true()
    await the(near(box(modal.element).width, 466)).should.be.true()
    await the(layoutOf(shell.animatedProperties)).should.eql([])
    await the(modal.hasFocus).should.be.true()
    await modal.grown()
    await a11yAudit()

    state.modal = false
    await settled()
    await the(modal.exists).should.be.false()
    await the(shell.kept('modal') === kept).should.be.true()
    await the(shell.showsKept('modal')).should.be.false()
    // focus went back
    await the(shell.kept('modal')!.contains(shell.focused)).should.be.false()
  })

  test('a surface that opens later is over one that stays rendered', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    state.modal = true
    await settled()
    state.menu = true
    await settled()
    const level = (name: string) => Number(new ShellSurfaceHarness(name).element.style.zIndex)
    // The menu is before the modal in the document.
    await the(level('menu') > level('capture')).should.be.true()
  })

  test('a context menu has its final box from the first frame, and its glass grows with clip-path', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new StudioPage('app')
    const post = new RailGroupHarness('post')
    await post.toggleMenu()
    const menu = post.menu!
    // as wide as its rows, with no wait
    await the(near(box(menu).width, 250)).should.be.true()
    await the(shell.animatedProperties.includes('clip-path')).should.be.true()
    await the(layoutOf(shell.animatedProperties)).should.eql([])
    await a11yAudit()
  })

  test('the mark of the chosen tab is one circle in the middle of the pill, and it moves with a transform', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const tabs = new RailTabsHarness('sections')
    const pill = box(tabs.pill)
    const mark = () => box(tabs.mark!)
    const [first, second, last] = tabs.tabs.map(box)
    // a circle, as large as a tab
    await the(near(mark().width, mark().height)).should.be.true()
    await the(mark().width >= 44).should.be.true()
    await tabs.styleOf(tabs.mark!, 'border-radius').should.equal('999px')
    // the same space to the pill at the top and at each side
    const space = mark().top - pill.top
    await the(space > 0).should.be.true()
    await the(near(mark().left - pill.left, space)).should.be.true()
    await the(near(pill.right - mark().right, space)).should.be.true()
    // the first and the last tab have the same space to the ends of the pill
    await the(near(first!.top - pill.top, pill.bottom - last!.bottom)).should.be.true()
    // each tab is 44 px or more
    for (const tab of [first!, second!, last!]) {
      await the(tab.width >= 44 && tab.height >= 44).should.be.true()
    }
    // the chosen tab has no mark of its own
    await tabs.styleOf(tabs.tabs[0]!, 'box-shadow').should.equal('none')

    await tabs.select('Calendar')
    // one mark moves: a transform, no layout
    await the(tabs.animatedProperties.includes('transform')).should.be.true()
    await the(layoutOf(tabs.animatedProperties)).should.eql([])
    await tabs.moved()
    const chosen = () => box(tabs.tabs.find(tab => tab.getAttribute('aria-selected') === 'true')!)
    await the(near(mark().top, chosen().top) && near(mark().left, chosen().left)).should.be.true()
    await tabs.select('Cafes')
    await tabs.moved()
    await the(near(box(tabs.pill).bottom - mark().bottom, space)).should.be.true()
    await a11yAudit()
  })

  test('a touch in the strip chooses a tab, as a tap on the page does', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new StudioPage('app')
    const tabs = new RailTabsHarness('sections')
    await shell.shellToolbar.tap(tabs.tabs[1]!)
    await the(tabs.selected).should.equal('Calendar')
    await the(state.tab).should.equal('calendar')
    await tabs.moved()
    await the(near(box(tabs.mark!).top, box(tabs.tabs[1]!).top)).should.be.true()
  })

  test('the scroll fade is over the edges of the content, and a bar at the top is over the fade', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new StudioPage('app')
    // a fade at each edge, 2.5rem
    await the(shell.scrollFade).should.eql({ top: 40, bottom: 40 })
    // no mask on the scroll box
    await shell.styleOf('main', 'mask-image').should.equal('none')
    // the fades take no pointer, and are under a part of the content with z-index 2
    await shell.styleOf('element', 'pointer-events', '::before').should.equal('none')
    await shell.styleOf('element', 'z-index', '::before').should.equal('1')
    await shell.styleOf('element', 'z-index', '::after').should.equal('1')
    // no scroll bar over the faded edge
    await shell.styleOf('main', 'scrollbar-width').should.equal('none')
    await a11yAudit()
  })

  test('the mirror makes no new copy for an attribute of focus, and waits while a surface moves', async function () {
    const state = new State()
    state.backdrop = 'mirror'
    await render(<template><Studio @state={{state}} /></template>)
    const shell = new StudioPage('app')
    await pause(300)
    const first = shell.mirrorFirst
    await the(first).should.not.be.null()
    shell.focusMark('data-focus-visible')
    shell.focusMark('tabindex')
    await pause(400)
    // the same copy
    await the(shell.mirrorFirst === first).should.be.true()

    state.rows = 4
    await settled()
    await waitUntil(() => shell.mirrorFirst !== first, { timeout: 2000 })
    // a change of the content makes a new copy
    await shell.textOf('mirrorCopy').should.include('Post 4')

    state.sheet = true
    await settled()
    const sheet = new ShellSurfaceHarness('new-post')
    await pause(150)
    // The mirror of the sheet has no copy while the sheet grows.
    await shell.textOf('mirrorCopy').should.not.include('Save the post')
    await sheet.grown()
    await waitUntil(() => shell.mirrorCopy?.textContent.includes('Save the post'), {
      timeout: 2000,
    })
  })

  test('the mirror of a video draws 30 frames a second at most, and not while the video is hidden', async function () {
    await render(
      <template>
        <AppShell @name="app" @railBackdrop="mirror" @railBackdropSource="#camera" as |shell|>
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
    const context = shell.mirrorMedia!.getContext('2d')!
    let drawn = 0
    context.drawImage = (() => void drawn++) as never
    const frames = async (count: number) => {
      for (let frame = 0; frame < count; frame++) await new Promise(requestAnimationFrame)
    }
    Object.defineProperty(camera, 'videoWidth', { value: 1280 })
    Object.defineProperty(camera, 'videoHeight', { value: 720 })
    camera.dispatchEvent(new Event('loadedmetadata'))
    const from = performance.now()
    await frames(12)
    const most = Math.ceil(((performance.now() - from) / 1000) * 30) + 1
    // it draws
    await the(drawn >= 2).should.be.true()
    // not on each frame of the screen
    await the(drawn <= most).should.be.true()

    camera.style.visibility = 'hidden'
    await frames(3)
    const count = drawn
    await frames(6)
    // no draw while the video does not show
    await the(drawn).should.equal(count)
    camera.style.visibility = ''
    await waitUntil(() => drawn > count, { timeout: 2000 })
  })
})

module('Integration | components | shell motion | a phone with no strip', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.phone)

  test('the mark of the floating tabs moves along the row', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const tabs = new RailTabsHarness('sections')
    const pill = box(tabs.pill)
    const mark = () => box(tabs.mark!)
    const space = mark().top - pill.top
    await the(near(mark().left - pill.left, space)).should.be.true()
    await the(near(pill.bottom - mark().bottom, space)).should.be.true()
    await tabs.select('Calendar')
    await tabs.moved()
    // The press can scroll the test page: read the tab again.
    const second = box(tabs.tabs[1]!)
    await the(near(mark().left, second.left) && near(mark().top, second.top)).should.be.true()
    await a11yAudit()
  })
})

module('Integration | components | shell motion | a desktop', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.desktop)

  test('the tabs of a bar are standard tabs, with no mark', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    await the(new RailTabsHarness('sections').mark).should.be.null()
    await a11yAudit()
  })
})
