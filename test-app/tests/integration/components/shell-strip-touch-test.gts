import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  AppShell,
  RailAction,
  RailButton,
  RailGroup,
  RailTabs,
  ShellToolbarItems,
  SidebarProvider,
} from '@ember-joinery/ember'
import {
  POSTURE_INPUTS as P,
  RailActionHarness,
  RailButtonHarness,
  RailGroupHarness,
  RailTabsHarness,
  ShellToolbarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'

class State {
  @tracked tab = 'posts'
  changes: string[] = []
  ran: string[] = []

  setTab = (tab: string, previous: string): void => {
    this.tab = tab
    this.changes.push(`${previous} to ${tab}`)
  }
  run = (name: string): void => {
    this.ran.push(name)
  }
}

module('Integration | components | shell | a touch in the strip', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  // On the device, a touch in the system strip has <html> as its target. The harness sends
  // `pointerdown` and `pointerup` there, at the middle of the control: `tap()`.
  test('each kind of control of the rail does its work', async function () {
    const state = new State()
    await render(
      <template>
        <SidebarProvider @name="nav" @cookieName={{false}} as |s|>
          <AppShell @name="app" as |shell|>
            <shell.Toolbar><s.Trigger /></shell.Toolbar>
            <shell.Sidebar>
              <s.Sidebar><s.Content><a href="#posts">All posts</a></s.Content></s.Sidebar>
            </shell.Sidebar>
            <shell.Main>
              <ShellToolbarItems>
                <RailButton @name="search" @label="Search" {{on "click" (fn state.run "search")}} />
                <RailGroup @name="post" @label="Post" as |group|>
                  <group.Button @label="New post" {{on "click" (fn state.run "new post")}} />
                  <group.Menu @label="More" as |menu|>
                    <menu.Item @onSelect={{fn state.run "pin"}}>Pin</menu.Item>
                  </group.Menu>
                </RailGroup>
                <RailTabs
                  @name="sections"
                  @label="Sections"
                  @value={{state.tab}}
                  @onValueChange={{state.setTab}}
                  as |tabs|
                >
                  <tabs.Tab @value="posts" @label="Posts" />
                  <tabs.Tab @value="cafes" @label="Cafes" />
                </RailTabs>
                <RailAction @name="camera" @label="Camera" {{on "click" (fn state.run "camera")}} />
              </ShellToolbarItems>
            </shell.Main>
          </AppShell>
        </SidebarProvider>
      </template>,
    )
    const rail = new ShellToolbarHarness()
    const tabs = new RailTabsHarness('sections')
    const post = new RailGroupHarness('post')

    // a tab: it is chosen, and the app hears it
    await rail.tap(tabs.tabs[1]!)
    await the(tabs.selected).should.equal('Cafes')
    await the(state.changes).should.eql(['posts to cafes'])

    // a button, a button of a group, the main action
    await rail.tap(new RailButtonHarness('search').element)
    await rail.tap(post.command('New post'))
    await rail.tap(new RailActionHarness('camera').element)
    await the(state.ran).should.eql(['search', 'new post', 'camera'])

    // the trigger of a context menu, and then a row of the menu
    await rail.tap(post.menuTrigger)
    await the(post.isMenuOpen).should.be.true()
    await Promise.all(post.menu!.getAnimations({ subtree: true }).map(motion => motion.finished))
    await rail.tap(post.menuRows.at(-1)!)
    await the(post.isMenuOpen).should.be.false()
    await the(state.ran.at(-1)).should.equal('pin')

    // the trigger of the sidebar: it opens the menu of the shell
    const [trigger] = rail.setControls()
    await rail.tap(trigger!)
    await the(rail.railSet).should.equal('menu')
  })

  // On a device the rail was empty while the DOM had its controls. `stripFaults` reads the
  // screen, not the DOM: each control must be in the strip and on top at its middle.
  module('the controls on the screen', function (hooks) {
    const posture = setupDevicePosture(hooks, P.closedPortrait)

    const rendered = async () => {
      await render(
        <template>
          <AppShell @name="app" as |shell|>
            <shell.Toolbar><RailButton @label="Menu" /></shell.Toolbar>
            <shell.Main>
              <ShellToolbarItems>
                <RailButton @name="search" @label="Search" />
                <RailTabs @name="sections" @label="Sections" @value="posts" as |tabs|>
                  <tabs.Tab @value="posts" @label="Posts" />
                  <tabs.Tab @value="cafes" @label="Cafes" />
                </RailTabs>
                <RailAction @name="camera" @label="Camera" />
              </ShellToolbarItems>
            </shell.Main>
          </AppShell>
        </template>,
      )
      return new ShellToolbarHarness()
    }

    test('each control is in the strip and on top', async function () {
      const rail = await rendered()
      await the(rail.stripFaults).should.eql([])
    })

    test('a control under another element is a fault', async function () {
      const rail = await rendered()
      const box = new RailButtonHarness('search').element.getBoundingClientRect()
      const cover = document.createElement('div')
      cover.style.cssText = `position:fixed;z-index:2147483647;left:${box.left}px;top:${box.top}px;width:${box.width}px;height:${box.height}px`
      document.body.append(cover)
      try {
        await the(rail.stripFaults).should.eql(['Search'])
      } finally {
        cover.remove()
      }
    })

    test('open in landscape, the controls of the app float on the page', async function () {
      const rail = await rendered()
      posture.set(P.openLandscape)
      await settled()
      await the(rail.stripFaults).should.eql([])
    })

    test('with no strip, each control is a fault', async function () {
      const rail = await rendered()
      posture.set(P.phone)
      await settled()
      await the(rail.stripFaults).should.eql(['Menu', 'Search', 'Posts', 'Cafes', 'Camera'])
    })
  })
})
