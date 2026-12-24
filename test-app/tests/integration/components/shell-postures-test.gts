import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import type { TOC } from '@ember/component/template-only'
import {
  AppShell,
  RailAction,
  RailButton,
  RailTabs,
  ShellPage,
  ShellSplit,
  ShellStack,
  ShellToolbarItems,
  SidebarProvider,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  POSTURE_INPUTS as P,
  RailActionHarness,
  RailButtonHarness,
  RailTabsHarness,
  ShellPageHarness,
  ShellToolbarHarness,
  setupDevicePosture,
  the,
  type DevicePostureEmulationInput,
} from '@ember-joinery/test-support'
import { cssBox as box } from 'test-app/tests/helpers/harnesses/components/shell'

/** A page with a bar that stays at its top, a menu button, tabs and a main action. */
const Studio: TOC<{ Args: { fullscreen?: boolean } }> = <template>
  <AppShell @name="app" @fullscreen={{@fullscreen}} as |shell|>
    <shell.Toolbar><RailButton @name="menu" @label="Menu" /></shell.Toolbar>
    <shell.Main>
      <div
        class="top-bar"
        style="position: sticky; top: 0; z-index: 5; height: 120px; background: white"
      >Posts of the week</div>
      <p style="height: 1600px">The posts</p>
      <ShellToolbarItems>
        <RailTabs @name="sections" @label="Sections" @value="posts" as |tabs|>
          <tabs.Tab @value="posts" @label="Posts" />
          <tabs.Tab @value="cafes" @label="Cafes" />
        </RailTabs>
        <RailAction @name="camera" @label="Camera" />
      </ShellToolbarItems>
    </shell.Main>
  </AppShell>
</template>

/** Where the middle of an element is, as parts of the screen: 0 to 1 from the left and the top. */
const placeOf = (element: Element, screen: Element) => {
  const [control, whole] = [box(element), box(screen)]
  const x = (control.left + control.width / 2 - whole.left) / whole.width
  const y = (control.top + control.height / 2 - whole.top) / whole.height
  return `${y < 0.5 ? 'top' : 'bottom'} ${x < 0.5 ? 'left' : 'right'}`
}

interface Expected {
  chrome: 'rail' | 'floating' | 'bar'
  /** Where the menu button and the main action are on the screen. */
  menu: string
  action: string
  /** Which controls are in the system strip. */
  inStrip: string[]
}

const POSTURES: [name: string, input: DevicePostureEmulationInput, expected: Expected][] = [
  [
    'closed in portrait',
    P.closedPortrait,
    {
      chrome: 'rail',
      menu: 'top right',
      action: 'bottom right',
      inStrip: ['menu', 'tabs', 'action'],
    },
  ],
  [
    'closed in landscape',
    P.closedLandscapeRight,
    {
      chrome: 'rail',
      menu: 'top right',
      action: 'bottom right',
      inStrip: ['menu', 'tabs', 'action'],
    },
  ],
  [
    'closed in landscape, the strip at the left',
    P.closedLandscapeLeft,
    {
      chrome: 'rail',
      menu: 'top left',
      action: 'bottom left',
      inStrip: ['menu', 'tabs', 'action'],
    },
  ],
  [
    'open in landscape',
    P.openLandscape,
    { chrome: 'rail', menu: 'top left', action: 'bottom right', inStrip: ['tabs', 'action'] },
  ],
  [
    'open in portrait',
    P.openPortrait,
    { chrome: 'floating', menu: 'top left', action: 'bottom right', inStrip: [] },
  ],
  [
    'a phone, installed',
    P.phoneInstalled,
    { chrome: 'floating', menu: 'top left', action: 'bottom right', inStrip: [] },
  ],
  [
    'a phone in Safari',
    P.phone,
    { chrome: 'floating', menu: 'top left', action: 'bottom right', inStrip: [] },
  ],
  [
    'Safari on the closed Duo',
    P.safariClosed,
    { chrome: 'floating', menu: 'top left', action: 'bottom right', inStrip: [] },
  ],
]

module('Integration | components | shell | each posture', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, P.closedPortrait)

  for (const [name, input, expected] of POSTURES) {
    test(`${name}: the chrome, the menu button, the main action and the tabs`, async function () {
      posture.set(input)
      await render(<template><Studio @fullscreen={{true}} /></template>)
      const shell = new AppShellHarness('app')
      const rail = shell.shellToolbar
      const menu = new RailButtonHarness('menu').element
      const action = new RailActionHarness('camera').element
      const tabs = new RailTabsHarness('sections')
      await the(shell.chrome).should.equal(expected.chrome)
      await the(rail.chrome).should.equal(expected.chrome)
      await the(placeOf(menu, shell.element)).should.equal(expected.menu)
      await the(placeOf(action, shell.element)).should.equal(expected.action)
      // the tabs show, with their mark
      await the(tabs.tabs.length).should.equal(2)
      await the(tabs.mark).should.not.be.null()
      await tabs.styleOf(tabs.pill, 'visibility').should.equal('visible')
      // which controls are in the strip
      const strip = input.outerWidth - input.innerWidth
      const stripBox = box(rail.element)
      const inStrip = (element: Element) => {
        const middle = box(element).left + box(element).width / 2
        return (
          expected.chrome === 'rail' && middle >= stripBox.left && middle <= stripBox.left + strip
        )
      }
      const found = [
        inStrip(menu) && 'menu',
        inStrip(tabs.pill) && 'tabs',
        inStrip(action) && 'action',
      ].filter(Boolean)
      await the(found).should.eql(expected.inStrip)
      // a touch can reach each control
      if (expected.chrome === 'rail') await the(rail.stripFaults).should.eql([])
      else await the(rail.floatingFaults).should.eql([])
    })
  }

  test('a desktop: a bar, with the controls in place and no rail', async function () {
    posture.set(P.desktop)
    await render(<template><Studio /></template>)
    const shell = new AppShellHarness('app')
    await the(shell.chrome).should.equal('bar')
    await the(shell.hasShellToolbar).should.be.false()
    // the menu button of the Toolbar block does not render: the app has it in its header
    await the(new RailButtonHarness('menu').exists).should.be.false()
    // the main action and the tabs are in the content, with their names
    const action = new RailActionHarness('camera').element
    const tabs = new RailTabsHarness('sections')
    await the(shell.main.contains(action)).should.be.true()
    await the(shell.main.contains(tabs.element)).should.be.true()
    await the(tabs.mark).should.be.null()
    await the(action.textContent.trim()).should.equal('Camera')
  })
})

module('Integration | components | shell | a touch on the floating controls', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, P.phoneInstalled)

  test('a bar that stays at the top of the page is under the floating controls', async function () {
    await render(<template><Studio @fullscreen={{true}} /></template>)
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar
    shell.main.scrollTop = 300
    // the bar of the page is under the menu button
    const [bar, menu] = [
      box(shell.main.querySelector('.top-bar')!),
      box(new RailButtonHarness('menu').element),
    ]
    await the(bar.top <= menu.top && bar.bottom >= menu.bottom).should.be.true()
    await the(rail.floatingFaults).should.eql([])
  })

  test('where the document scrolls, the floating controls are over the page too', async function () {
    await render(<template><Studio /></template>)
    await the(new ShellToolbarHarness().floatingFaults).should.eql([])
  })

  test('a control under another element is a fault', async function () {
    await render(<template><Studio @fullscreen={{true}} /></template>)
    const rail = new ShellToolbarHarness()
    const camera = new RailActionHarness('camera').element
    // The box of the tests is smaller than the phone: bring the control into view first.
    camera.scrollIntoView({ block: 'nearest' })
    const at = camera.getBoundingClientRect()
    const cover = document.createElement('div')
    cover.style.cssText = `position:fixed;z-index:2147483647;left:${at.left}px;top:${at.top}px;width:${at.width}px;height:${at.height}px`
    document.body.append(cover)
    try {
      await the(rail.floatingFaults).should.eql(['Camera'])
    } finally {
      cover.remove()
    }
  })

  test('with the rail in the strip, each control is a fault for the floating check', async function () {
    posture.set(P.closedPortrait)
    await render(<template><Studio @fullscreen={{true}} /></template>)
    await the(new ShellToolbarHarness().floatingFaults).should.eql([
      'Menu',
      'Posts',
      'Cafes',
      'Camera',
    ])
  })
})

class Pages {
  @tracked cafe = false
  close = (): void => {
    this.cafe = false
  }
}

module('Integration | components | shell | open in landscape, split', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, P.openLandscape)

  const rendered = async (pages: Pages) => {
    await render(
      <template>
        <SidebarProvider @name="nav" @cookieName={{false}} @defaultOpen={{false}} as |s|>
          <AppShell @name="app" as |shell|>
            <shell.Toolbar><s.Trigger /></shell.Toolbar>
            <shell.Sidebar>
              <s.Sidebar @collapsible="offcanvas">
                <s.Header><s.Trigger @label="Close the menu" /></s.Header>
                <s.Content><a href="#posts">All posts</a></s.Content>
              </s.Sidebar>
            </shell.Sidebar>
            <shell.Main>
              <ShellSplit as |split|>
                <split.List @label="Cafes"><p>The cafes</p></split.List>
                <split.Detail @label="Cafe">
                  <ShellStack @name="cafe">
                    <ShellPage @name="none" @title="Choose a cafe" />
                    {{#if pages.cafe}}
                      <ShellPage @name="sol" @title="Cafe Sol" @onBack={{pages.close}} />
                    {{/if}}
                  </ShellStack>
                </split.Detail>
              </ShellSplit>
              <ShellToolbarItems><RailAction @label="Camera" /></ShellToolbarItems>
            </shell.Main>
          </AppShell>
        </SidebarProvider>
      </template>,
    )
    return new AppShellHarness('app').shellToolbar
  }

  test('a page that comes into the split does not move, and the rail has no Back control', async function () {
    const pages = new Pages()
    const rail = await rendered(pages)
    pages.cafe = true
    await rerender()
    const page = new ShellPageHarness('sol')
    await page.styleOf('element', 'animation-name').should.equal('none')
    await settled()
    // the page is one screen tall, in the side of the detail
    await the(box(page.element).height > 600).should.be.true()
    await the(rail.backControl).should.be.null()
    // the menu button stays
    await the(rail.setControlNames()).should.eql(['Toggle Sidebar', 'Camera'])
    await the(rail.stripFaults).should.eql([])
    // a page that goes does not move
    pages.cafe = false
    await rerender()
    await the(new AppShellHarness('app').animatedProperties).should.eql([])
    await settled()
  })

  test('closed in portrait, the same pages are not split: Back takes the place of the menu button', async function () {
    posture.set(P.closedPortrait)
    const pages = new Pages()
    const rail = await rendered(pages)
    pages.cafe = true
    await settled()
    await the(rail.backControl).should.not.be.null()
    await the(rail.setControlNames()).should.eql(['Back to Choose a cafe', 'Camera'])
  })

  test('while the sidebar is open, the floating menu button does not show over it', async function () {
    const rail = await rendered(new Pages())
    const [trigger] = rail.setControls()
    await rail.styleOf(trigger!, 'visibility').should.equal('visible')
    await rail.press('Toggle Sidebar')
    await rail.styleOf(trigger!, 'visibility').should.equal('hidden')
    // the trigger in the sidebar closes it, and the button shows again
    const own = document.querySelector<HTMLElement>(
      '[data-jn-app-shell-sidebar] [data-slot="sidebar-trigger"]',
    )!
    own.click()
    await settled()
    await rail.styleOf(trigger!, 'visibility').should.equal('visible')
  })
})
