import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Home, Inbox, Plus } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Button,
  Collapsible,
  DropdownMenu,
  Icon,
  SidebarProvider,
  UseSidebar,
  sidebarStateFromCookie,
} from '@ember-joinery/ember'
import {
  CollapsibleHarness,
  DropdownMenuHarness,
  SidebarHarness,
  SidebarMenuButtonHarness,
  SidebarMenuSubButtonHarness,
  pressKey,
  tab,
  the,
} from '@ember-joinery/test-support'
import { Sidebar } from 'test-app/tests/helpers/harnesses/components/sidebar'

/** The test's own element with `data-test-<id>`, the nth one with `index`. */
const fixture = (id: string, index = 0) => new FixtureHarness(id, index)

/** Ends any transitions, so the sidebar is measured where it rests. */
function settle(element: Element | null): void {
  for (const animation of element?.getAnimations({ subtree: true }) ?? []) animation.finish()
}

function clearCookie(): void {
  document.cookie = 'sidebar_state=; path=/; max-age=0'
}

class State {
  @tracked open = true
  setOpen = (open: boolean) => (this.open = open)
}

class Breakpoint {
  @tracked width = 768
}

const SCHEMES = ['light', 'dark'] as const

/** A page with no block params, as a route's template rendered through an outlet. */
const RoutedPage: TOC<{ Element: null }> = <template>
  <UseSidebar as |sidebar|>
    <sidebar.Trigger />
    <p data-test-state>{{sidebar.state}} {{if sidebar.isMobile "mobile" "desktop"}}</p>
    <button type="button" data-test-toggle {{on "click" sidebar.toggleSidebar}}>Toggle</button>
  </UseSidebar>
</template>

module('Integration | components | sidebar', function (hooks) {
  setupRenderingTest(hooks)
  hooks.afterEach(clearCookie)

  test("it renders upstream's parts, with upstream's classes and data attributes", async function () {
    await render(
      <template>
        <SidebarProvider @name="app" as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Header>Acme</sidebar.Header>
            <sidebar.Content>
              <sidebar.Group>
                <sidebar.GroupLabel>Application</sidebar.GroupLabel>
                <sidebar.GroupAction title="Add Project">
                  <Icon @icon={{Plus}} />
                  <span class="sr-only">Add Project</span>
                </sidebar.GroupAction>
                <sidebar.GroupContent>
                  <sidebar.Menu>
                    <sidebar.MenuItem>
                      <sidebar.MenuButton @isActive={{true}} @name="home">
                        <Icon @icon={{Home}} />
                        <span>Home</span>
                      </sidebar.MenuButton>
                      <sidebar.MenuBadge>24</sidebar.MenuBadge>
                    </sidebar.MenuItem>
                    <sidebar.MenuItem>
                      <sidebar.MenuButton @as="a" href="/inbox">
                        <Icon @icon={{Inbox}} />
                        <span>Inbox</span>
                      </sidebar.MenuButton>
                      <sidebar.MenuSub>
                        <sidebar.MenuSubItem>
                          <sidebar.MenuSubButton href="/unread">Unread</sidebar.MenuSubButton>
                        </sidebar.MenuSubItem>
                      </sidebar.MenuSub>
                    </sidebar.MenuItem>
                  </sidebar.Menu>
                </sidebar.GroupContent>
              </sidebar.Group>
              <sidebar.Separator />
            </sidebar.Content>
            <sidebar.Footer>Footer</sidebar.Footer>
            <sidebar.Rail />
          </sidebar.Sidebar>
          <sidebar.Inset>
            <sidebar.Trigger />
          </sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar('app')
    await sidebar.classesOf('element').should.include('jn-sidebar-wrapper')
    await sidebar.classesOf('element').should.include('group/sidebar-wrapper')
    await sidebar.attributeOf('element', 'data-slot').should.equal('sidebar-wrapper')
    await sidebar.attributeOf('element', 'data-test-jn').should.equal('sidebar')

    // the desktop panel keeps the group and peer markers
    await the(rendering(sidebar.panel!).classes).should.eql(['group', 'jn-sidebar', 'peer'])
    await sidebar.attributeOf('panel', 'data-slot').should.equal('sidebar')
    await sidebar.attributeOf('panel', 'data-state').should.equal('expanded')
    await sidebar.attributeOf('panel', 'data-collapsible').should.equal('')
    await sidebar.attributeOf('panel', 'data-variant').should.equal('sidebar')
    await sidebar.attributeOf('panel', 'data-side').should.equal('left')
    await sidebar.classesOf('gap').should.include('jn-sidebar-gap')
    await sidebar.classesOf('container').should.include('jn-sidebar-container')
    await sidebar.attributeOf('container', 'data-side').should.equal('left')
    await sidebar.classesOf('inner').should.include('jn-sidebar-inner')
    await sidebar.attributeOf('inner', 'data-sidebar').should.equal('sidebar')

    for (const [slot, sidebarAttr, tag] of [
      ['sidebar-header', 'header', 'DIV'],
      ['sidebar-content', 'content', 'DIV'],
      ['sidebar-group', 'group', 'DIV'],
      ['sidebar-group-label', 'group-label', 'DIV'],
      ['sidebar-group-action', 'group-action', 'BUTTON'],
      ['sidebar-group-content', 'group-content', 'DIV'],
      ['sidebar-menu', 'menu', 'UL'],
      ['sidebar-menu-item', 'menu-item', 'LI'],
      ['sidebar-menu-badge', 'menu-badge', 'DIV'],
      ['sidebar-menu-sub', 'menu-sub', 'UL'],
      ['sidebar-menu-sub-item', 'menu-sub-item', 'LI'],
      ['sidebar-separator', 'separator', 'DIV'],
      ['sidebar-footer', 'footer', 'DIV'],
      ['sidebar-rail', 'rail', 'BUTTON'],
      ['sidebar-inset', undefined, 'MAIN'],
      ['sidebar-trigger', 'trigger', 'BUTTON'],
    ] as const) {
      const element = sidebar.slot(slot)
      // slot
      await sidebar.classesOf(element).should.include(`jn-${slot}`)
      await sidebar.tagNameOf(element).should.equal(tag.toLowerCase())
      if (sidebarAttr) await sidebar.attributeOf(element, 'data-sidebar').should.equal(sidebarAttr)
      // slot: as upstream's
      else await sidebar.attributeOf(element, 'data-sidebar').should.be.null()
    }
    await sidebar.classesOf(sidebar.slot('sidebar-menu-item')).should.include('group/menu-item')
    await sidebar
      .classesOf(sidebar.slot('sidebar-menu-sub-item'))
      .should.include('group/menu-sub-item')
    const separator = sidebar.slot('sidebar-separator')
    await sidebar.attributeOf(separator, 'role').should.equal('none')
    await sidebar.attributeOf(separator, 'aria-hidden').should.equal('true')
    await sidebar.attributeOf(separator, 'data-orientation').should.equal('horizontal')

    const home = sidebar.menuButton('Home')
    await home.tagNameOf().should.equal('button')
    await home.attributeOf('element', 'data-slot').should.equal('sidebar-menu-button')
    await the(rendering(home.element).classes).should.eql([
      'group/menu-button',
      'jn-sidebar-menu-button',
      'jn-sidebar-menu-button-size-default',
      'jn-sidebar-menu-button-variant-default',
      'peer/menu-button',
    ])
    await home.attributeOf('element', 'data-sidebar').should.equal('menu-button')
    await home.attributeOf('element', 'data-size').should.equal('default')
    await home.attributeOf('element', 'data-active').should.equal('true')
    await home.read('isActive').should.be.true()
    await home.read('variant').should.equal('default')
    await new SidebarMenuButtonHarness('home').read('label').should.equal('Home')
    const inbox = sidebar.menuButton('Inbox')
    await inbox.tagNameOf().should.equal('a')
    await inbox.attributeOf('element', 'data-active').should.equal('false')
    await inbox.read('href').should.equal('/inbox')
    const unread = sidebar.menuSubButton('Unread')
    await unread.tagNameOf().should.equal('a')
    await unread.classesOf().should.include('jn-sidebar-menu-sub-button')
    await unread.attributeOf('element', 'data-slot').should.equal('sidebar-menu-sub-button')
    await unread.attributeOf('element', 'data-sidebar').should.equal('menu-sub-button')
    await unread.attributeOf('element', 'data-size').should.equal('md')
    await unread.attributeOf('element', 'data-active').should.equal('false')

    await sidebar.read('menuButtonLabels').should.eql(['Home', 'Inbox'])
    await sidebar.read('menuSubButtonLabels').should.eql(['Unread'])
    await sidebar.read('groupLabels').should.eql(['Application'])
    await sidebar.read('badges').should.eql(['24'])
    await sidebar.read('state').should.equal('expanded')
    await sidebar.read('isOpen').should.be.true()
    await sidebar.read('isMobile').should.be.false()
    await sidebar.read('variant').should.equal('sidebar')
    await sidebar.read('side').should.equal('left')
    await sidebar.tagNameOf('inset').should.equal('main')
    await sidebar.attributeOf('trigger', 'data-test-jn').should.equal('button')
    await sidebar.attributeOf('trigger', 'data-variant').should.equal('ghost')
    await sidebar.attributeOf('trigger', 'data-size').should.equal('icon-sm')
    await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('true')
    await sidebar.textOf('trigger').should.equal('Toggle Sidebar')
    await sidebar.classesOf('triggerIcon').should.include('jn-rtl-flip')
    await sidebar.attributeOf('rail', 'aria-label').should.equal('Toggle Sidebar')
    await sidebar.attributeOf('rail', 'title').should.equal('Toggle Sidebar')
    await sidebar.attributeOf('rail', 'tabindex').should.equal('-1')
    await a11yAudit()
  })

  test('its style sheet lays it out, without Tailwind', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Header>Acme</sidebar.Header>
            <sidebar.Content>
              <sidebar.Group>
                <sidebar.GroupLabel>Projects</sidebar.GroupLabel>
                <sidebar.Menu>
                  <sidebar.MenuItem>
                    <sidebar.MenuButton @name="default">Default</sidebar.MenuButton>
                  </sidebar.MenuItem>
                  <sidebar.MenuItem>
                    <sidebar.MenuButton @size="sm" @name="sm">Small</sidebar.MenuButton>
                  </sidebar.MenuItem>
                  <sidebar.MenuItem>
                    <sidebar.MenuButton @size="lg" @variant="outline" @name="lg">
                      Large
                    </sidebar.MenuButton>
                  </sidebar.MenuItem>
                </sidebar.Menu>
              </sidebar.Group>
            </sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset>Page</sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    // the wrapper is a row
    await sidebar.styleOf('element', 'display').should.equal('flex')
    // md:block, on a wide screen
    await sidebar.styleOf('panel', 'display').should.equal('block')
    await sidebar.styleOf('container', 'position').should.equal('fixed')
    // --sidebar-width, 16rem
    await sidebar.styleOf('container', 'width').should.equal('256px')
    // its inner edge
    await sidebar.styleOf('container', 'border-right-width').should.equal('1px')
    // the gap holds its room on the page
    await sidebar.styleOf('gap', 'width').should.equal('256px')
    await sidebar
      .styleOf('inner', 'background-color')
      .should.equal(await sidebar.styleOf('inner', 'background-color'))
    // bg-sidebar
    await sidebar.styleOf('inner', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // p-2
    await sidebar.styleOf(sidebar.slot('sidebar-header'), 'padding').should.equal('8px')
    await new SidebarMenuButtonHarness('default').styleOf('element', 'height').should.equal('32px')
    await new SidebarMenuButtonHarness('sm').styleOf('element', 'height').should.equal('28px')
    await new SidebarMenuButtonHarness('lg').styleOf('element', 'height').should.equal('48px')
    await new SidebarMenuButtonHarness('lg').read('variant').should.equal('outline')
    // the outline variant draws its ring with a shadow
    await new SidebarMenuButtonHarness('lg')
      .styleOf('element', 'box-shadow')
      .should.not.equal('none')
    const label = sidebar.slot('sidebar-group-label')
    // h-8
    await sidebar.styleOf(label, 'height').should.equal('32px')
    // text-xs
    await sidebar.styleOf(label, 'font-size').should.equal('12px')
    // the page takes the rest
    await sidebar.styleOf('inset', 'flex-grow').should.equal('1')
    await a11yAudit()
  })

  test('the trigger, the rail and the keyboard shortcut open and close it; the state is kept in a cookie', async function () {
    clearCookie()
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar @collapsible="icon">
            <sidebar.Content>Content</sidebar.Content>
            <sidebar.Rail />
          </sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    // no cookie yet
    await the(sidebarStateFromCookie()).should.be.undefined()
    // data-collapsible is empty while open
    await sidebar.read('collapsible').should.be.null()

    await sidebar.toggle()
    settle(sidebar.panel)
    await sidebar.read('state').should.equal('collapsed')
    await sidebar.read('isOpen').should.be.false()
    await sidebar.attributeOf('panel', 'data-collapsible').should.equal('icon')
    await sidebar.read('collapsible').should.equal('icon')
    await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('false')
    // --sidebar-width-icon, 3rem
    await sidebar.styleOf('container', 'width').should.equal('48px')
    // the cookie says closed
    await the(document.cookie).should.include('sidebar_state=false')
    await the(sidebarStateFromCookie()).should.be.false()

    await sidebar.toggleWithRail()
    // the rail opens it
    await sidebar.read('isOpen').should.be.true()
    await the(sidebarStateFromCookie()).should.be.true()

    await sidebar.focusTrigger()
    // Ctrl+B is taken
    await sidebar.read('pressShortcut').should.be.true()
    // Ctrl+B closes it
    await sidebar.read('isOpen').should.be.false()
    await sidebar.pressShortcut({ metaKey: true })
    // ⌘B opens it
    await sidebar.read('isOpen').should.be.true()
    // b alone is left alone
    await the(await pressKey('b')).should.be.false()
    await sidebar.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('the rail in a form opens and closes the sidebar, and does not send the form', async function () {
    const sent: string[] = []
    const send = (event: SubmitEvent) => {
      event.preventDefault()
      sent.push('sent')
    }
    await render(
      <template>
        <form aria-label="Settings" {{on "submit" send}}>
          <SidebarProvider as |sidebar|>
            <sidebar.Sidebar @collapsible="icon">
              <sidebar.Content>Content</sidebar.Content>
              <sidebar.Rail />
            </sidebar.Sidebar>
          </SidebarProvider>
        </form>
      </template>,
    )
    const sidebar = new Sidebar()
    await sidebar.toggleWithRail()
    await sidebar.read('isOpen').should.be.false()
    await the(sent).should.eql([])
    await a11yAudit()
  })

  test('offcanvas slides it off the screen', async function () {
    await render(
      <template>
        <SidebarProvider @defaultOpen={{false}} as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Content>Content</sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    settle(sidebar.panel)
    // @defaultOpen={{false}} starts it closed
    await sidebar.read('state').should.equal('collapsed')
    await sidebar.read('collapsible').should.equal('offcanvas')
    // off the left edge
    await sidebar.styleOf('container', 'left').should.equal('-256px')
    // and gives the page its room back
    await sidebar.styleOf('gap', 'width').should.equal('0px')
    await sidebar.open()
    settle(sidebar.panel)
    await sidebar.styleOf('container', 'left').should.equal('0px')
    await a11yAudit()
  })

  test('slid off the screen, its items are out of the tab order; the rail stays', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <SidebarProvider @defaultOpen={{false}} as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Content>
              <sidebar.Menu>
                <sidebar.MenuItem>
                  <sidebar.MenuButton>Home</sidebar.MenuButton>
                  <sidebar.MenuAction aria-label="More" />
                </sidebar.MenuItem>
                <sidebar.MenuItem>
                  <sidebar.MenuButton @as="a" href="#inbox">Inbox</sidebar.MenuButton>
                </sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
            <sidebar.Rail />
          </sidebar.Sidebar>
          <sidebar.Inset>
            <sidebar.Trigger />
            <button type="button" data-test-after>After</button>
          </sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    settle(sidebar.panel)
    // gone, it hides its items
    await sidebar.styleOf('container', 'visibility').should.equal('hidden')
    // but for the rail
    await sidebar.styleOf('rail', 'visibility').should.equal('visible')

    await sidebar.focusTrigger()
    await tab({ shift: true })
    // Shift+Tab from the trigger skips the sidebar
    await fixture('before').isFocusedAt().should.be.true()
    await tab()
    // and Tab skips it the other way
    await sidebar.isFocusedAt('trigger').should.be.true()
    await tab()
    await fixture('after').isFocusedAt().should.be.true()
    await a11yAudit()

    await sidebar.toggleWithRail()
    // the rail still opens it
    await sidebar.read('isOpen').should.be.true()
    // on the way in, its items show at once
    await sidebar.styleOf('container', 'visibility').should.equal('visible')
    await fixture('before').locate().focus()
    await tab()
    // open, Tab reaches its items
    await sidebar.menuButton('Home').read('isFocused').should.be.true()
    await tab()
    await sidebar.isFocusedAt(sidebar.elements('menu-action')[0]!).should.be.true()
    await tab()
    await sidebar.menuButton('Inbox').read('isFocused').should.be.true()

    await sidebar.pressShortcut()
    // Ctrl+B closes it, with focus in it
    await sidebar.read('isOpen').should.be.false()
    // focus goes to the trigger, not off the screen
    await sidebar.isFocusedAt('trigger').should.be.true()
    // on the way out, it stays visible while it slides
    await sidebar.styleOf('container', 'visibility').should.equal('visible')
    settle(sidebar.panel)
    await sidebar.styleOf('container', 'visibility').should.equal('hidden')
    await a11yAudit()
  })

  test('collapsed to its icons, its items stay in the tab order', async function () {
    await render(
      <template>
        <SidebarProvider @defaultOpen={{false}} as |sidebar|>
          <sidebar.Sidebar @collapsible="icon">
            <sidebar.Content>
              <sidebar.Menu>
                <sidebar.MenuItem>
                  <sidebar.MenuButton @tooltip="Home">
                    <Icon @icon={{Home}} />
                    <span>Home</span>
                  </sidebar.MenuButton>
                </sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    settle(sidebar.panel)
    await sidebar.styleOf('container', 'visibility').should.equal('visible')
    const home = sidebar.menuButton('Home')
    await home.focus()
    await sidebar.pressShortcut()
    await sidebar.read('isOpen').should.be.true()
    await sidebar.pressShortcut()
    await sidebar.read('isOpen').should.be.false()
    // its icons still show, so focus stays where it is
    await home.read('isFocused').should.be.true()
    await sidebar.focusTrigger()
    await tab({ shift: true })
    // Shift+Tab from the trigger reaches it
    await home.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('an open sidebar’s trigger rests as a ghost Button does, in light and dark', async function () {
    await render(
      <template>
        {{#each SCHEMES as |scheme|}}
          <div class={{scheme}}>
            <SidebarProvider
              @name={{scheme}}
              @keyboardShortcut={{false}}
              style="min-height: 0"
              as |sidebar|
            >
              <sidebar.Sidebar><sidebar.Content>{{scheme}}</sidebar.Content></sidebar.Sidebar>
              <sidebar.Inset @as="div">
                <sidebar.Trigger />
                <Button @variant="ghost" @size="icon-sm" data-test-ghost>Ghost</Button>
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-expanded="true"
                  data-test-expanded
                >Menu</Button>
              </sidebar.Inset>
            </SidebarProvider>
            <SidebarProvider @keyboardShortcut={{false}} style="min-height: 0" as |sidebar|>
              <Button @variant="ghost" data-test-own {{sidebar.trigger}}>Own</Button>
            </SidebarProvider>
          </div>
        {{/each}}
      </template>,
    )
    for (const [index, scheme] of SCHEMES.entries()) {
      const sidebar = new SidebarHarness(scheme)
      // the elements of this scheme: one of each in each scheme, in document order
      const ghost = fixture('ghost', index)
      const ghostBackground = await ghost.styleOf('element', 'background-color')
      await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('true')
      // ${scheme}: the sheet's ghost rule fills an expanded Button
      await fixture('expanded', index)
        .styleOf('element', 'background-color')
        .should.not.equal(ghostBackground)
      // the Trigger, then {{sidebar.trigger}} on a ghost Button
      for (const element of [sidebar.trigger, fixture('own', index).element]) {
        await sidebar.attributeOf(element, 'aria-expanded').should.equal('true')
        await sidebar.classesOf(element).should.include('jn-sidebar-trigger')
        // ${scheme}: the trigger, open, has a ghost Button's resting background
        await sidebar.styleOf(element, 'background-color').should.equal(ghostBackground)
        // ${scheme}: the trigger, open, has a ghost Button's resting colour
        await sidebar
          .styleOf(element, 'color')
          .should.equal(await ghost.styleOf('element', 'color'))
      }
      await sidebar.toggle()
      await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('false')
      await sidebar
        .styleOf('trigger', 'background-color')
        .should.equal(await ghost.styleOf('element', 'background-color'))
    }
    await a11yAudit()
  })

  test('controlled, it shows @open and tells @onOpenChange', async function () {
    const state = new State()
    const heard: boolean[] = []
    const onOpenChange = (open: boolean) => {
      heard.push(open)
      state.setOpen(open)
    }
    await render(
      <template>
        <SidebarProvider @open={{state.open}} @onOpenChange={{onOpenChange}} as |sidebar|>
          <sidebar.Sidebar><sidebar.Content>Content</sidebar.Content></sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    await sidebar.toggle()
    await the(heard).should.eql([false])
    await sidebar.read('isOpen').should.be.false()
    state.setOpen(true)
    await settled()
    // it follows @open
    await sidebar.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('controlled without @onOpenChange, it stays as @open says', async function () {
    await render(
      <template>
        <SidebarProvider @open={{true}} as |sidebar|>
          <sidebar.Sidebar><sidebar.Content>Content</sidebar.Content></sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    await sidebar.toggle()
    await sidebar.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('@keyboardShortcut changes the key, or turns it off', async function () {
    await render(
      <template>
        <SidebarProvider @name="k" @keyboardShortcut="k" style="min-height: 0" as |sidebar|>
          <sidebar.Sidebar><sidebar.Content>K</sidebar.Content></sidebar.Sidebar>
        </SidebarProvider>
        <SidebarProvider @name="off" @keyboardShortcut={{false}} style="min-height: 0" as |sidebar|>
          <sidebar.Sidebar><sidebar.Content>Off</sidebar.Content></sidebar.Sidebar>
        </SidebarProvider>
      </template>,
    )
    const k = new SidebarHarness('k')
    const off = new SidebarHarness('off')
    await k.pressShortcut()
    // Ctrl+B is not its shortcut
    await k.read('isOpen').should.be.true()
    await k.pressShortcut({ key: 'k' })
    // Ctrl+K is
    await k.read('isOpen').should.be.false()
    // no shortcut opens or closes the other
    await off.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('@cookieName names the cookie, and false keeps none', async function () {
    clearCookie()
    await render(
      <template>
        <SidebarProvider @name="named" @cookieName="nav_state" style="min-height: 0" as |sidebar|>
          <sidebar.Sidebar><sidebar.Content>Named</sidebar.Content></sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
        <SidebarProvider
          @name="none"
          @cookieName={{false}}
          @keyboardShortcut={{false}}
          style="min-height: 0"
          as |sidebar|
        >
          <sidebar.Sidebar><sidebar.Content>None</sidebar.Content></sidebar.Sidebar>
          <sidebar.Inset @as="div"><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    await new SidebarHarness('named').toggle()
    await the(sidebarStateFromCookie('nav_state')).should.be.false()
    await new SidebarHarness('none').toggle()
    // none written
    await the(sidebarStateFromCookie()).should.be.undefined()
    document.cookie = 'nav_state=; path=/; max-age=0'
    await a11yAudit()
  })

  test('the floating and inset variants, and a sidebar on the right', async function () {
    await render(
      <template>
        <SidebarProvider @name="floating" style="min-height: 0" as |sidebar|>
          <sidebar.Sidebar @variant="floating" @collapsible="icon">
            <sidebar.Content>Floating</sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset @as="div"><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
        <SidebarProvider @name="inset" style="min-height: 0" as |sidebar|>
          <sidebar.Sidebar @variant="inset" @side="right">
            <sidebar.Content>Inset</sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset>Page</sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const floating = new Sidebar('floating')
    await floating.read('variant').should.equal('floating')
    // p-2 around the panel
    await floating.styleOf('container', 'padding-top').should.equal('8px')
    // no border
    await floating.styleOf('container', 'border-right-width').should.equal('0px')
    // a floating panel has a ring and shadow
    await floating.styleOf('inner', 'box-shadow').should.not.equal('none')
    await floating.toggle()
    settle(floating.panel)
    // icon width, plus room: 3rem + 1rem + 2px
    await floating.styleOf('container', 'width').should.equal('66px')

    const inset = new Sidebar('inset')
    await inset.read('side').should.equal('right')
    // against the right edge
    await inset.styleOf('container', 'right').should.equal('0px')
    // md:peer-data-[variant=inset]:m-2
    await inset.styleOf('inset', 'margin-top').should.equal('8px')
    await inset
      .styleOf('inset', 'border-top-left-radius')
      .should.equal(await inset.styleOf('inset', 'border-top-right-radius'))
    // the wrapper takes the sidebar colour around an inset page
    await inset.styleOf('element', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })

  test('collapsible="none" is a plain panel', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar @collapsible="none" class="h-auto">
            <sidebar.Content>Always here</sidebar.Content>
          </sidebar.Sidebar>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    await sidebar.classesOf('panel').should.include('jn-sidebar-static')
    await sidebar.classesOf('panel').should.include('h-auto')
    await sidebar.attributeOf('panel', 'data-slot').should.equal('sidebar')
    await sidebar.attributeOf('panel', 'data-state').should.be.null()
    await sidebar.read('collapsible').should.equal('none')
    await sidebar.read('state').should.be.null()
    await sidebar.styleOf('panel', 'width').should.equal('256px')
    await sidebar.styleOf('panel', 'display').should.equal('flex')
    await a11yAudit()
  })

  test('below the mobile breakpoint it is a sheet, with its own open state', async function () {
    await render(
      <template>
        <SidebarProvider @mobileBreakpoint={{100000}} as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Content>
              <sidebar.Menu>
                <sidebar.MenuItem>
                  <sidebar.MenuButton @tooltip="Home">Home</sidebar.MenuButton>
                </sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset>
            <sidebar.Trigger />
            <p>{{if sidebar.isMobile "mobile" "desktop"}}</p>
          </sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    await sidebar.read('isMobile').should.be.true()
    // it yields isMobile
    await sidebar.textOf('insetParagraph').should.equal('mobile')
    // the sheet starts closed, whatever the desktop state
    await sidebar.read('isOpen').should.be.false()
    await sidebar.read('panel').should.be.null()
    await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('false')

    await sidebar.toggle()
    await sidebar.read('isOpen').should.be.true()
    await sidebar.read('state').should.equal('expanded')
    await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('true')
    await sidebar.classesOf('panel').should.include('jn-sheet-content')
    await sidebar.classesOf('panel').should.include('jn-sidebar-mobile')
    await sidebar.attributeOf('panel', 'data-sidebar').should.equal('sidebar')
    await sidebar.attributeOf('panel', 'data-mobile').should.equal('true')
    await sidebar.attributeOf('panel', 'role').should.equal('dialog')
    // named for screen readers
    await sidebar.sheet.read('label').should.equal('Sidebar')
    await the(sidebar.sheet.description?.textContent).should.equal('Displays the mobile sidebar.')
    // no close button, as upstream hides it
    await sidebar.sheet.read('closeButton').should.be.null()
    await sidebar.read('side').should.equal('left')
    // p-0
    await sidebar.styleOf('panel', 'padding-top').should.equal('0px')
    // its content in a column
    await sidebar.styleOf('mobileInner', 'display').should.equal('flex')
    // the menu is in the sheet
    await sidebar.read('menuButtonLabels').should.eql(['Home'])
    // and the sheet’s parts are the sidebar’s
    await the(sidebar.elements('menu')).should.have.length(1)
    const home = sidebar.menuButton('Home')
    await home.hover()
    // no tooltips on mobile
    await home.read('isTooltipShown').should.be.false()
    await a11yAudit()

    await sidebar.close()
    // Escape closes it
    await sidebar.read('isOpen').should.be.false()
    // focus goes back to the trigger
    await sidebar.isFocusedAt('trigger').should.be.true()

    await sidebar.pressShortcut()
    // the shortcut opens the sheet
    await sidebar.read('isOpen').should.be.true()
    await sidebar.pressOutside()
    // a press outside closes it
    await sidebar.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('it follows @mobileBreakpoint as it changes', async function () {
    const breakpoint = new Breakpoint()
    await render(
      <template>
        <SidebarProvider @mobileBreakpoint={{breakpoint.width}} as |sidebar|>
          <sidebar.Sidebar><sidebar.Content>Content</sidebar.Content></sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    // a ${window.innerWidth}px window is wider than 768px
    await sidebar.read('isMobile').should.be.false()
    breakpoint.width = window.innerWidth + 1
    await settled()
    // one pixel narrower than the breakpoint, it is a sheet
    await sidebar.read('isMobile').should.be.true()
    breakpoint.width = window.innerWidth
    await settled()
    // as wide as the breakpoint, it is not
    await sidebar.read('isMobile').should.be.false()
    // and the desktop sidebar kept its state
    await sidebar.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('a menu button with a tooltip shows it only while the sidebar is collapsed', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar @collapsible="icon">
            <sidebar.Content>
              <sidebar.Menu>
                <sidebar.MenuItem>
                  <sidebar.MenuButton @tooltip="Inbox">
                    <Icon @icon={{Inbox}} />
                    <span>Inbox</span>
                  </sidebar.MenuButton>
                </sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    const inbox = sidebar.menuButton('Inbox')
    await inbox.hover()
    // expanded: the label is there already
    await inbox.read('isTooltipShown').should.be.false()
    // so it says nothing more
    await inbox.read('tooltip').should.equal('')
    await inbox.unhover()

    await sidebar.toggle()
    settle(sidebar.panel)
    // collapsed to its icon: size-8
    await inbox.styleOf('element', 'width').should.equal('32px')
    await inbox.hover()
    await inbox.read('isTooltipShown').should.be.true()
    await inbox.read('tooltip').should.equal('Inbox')
    await inbox.attributeOf('tooltipElement', 'data-side').should.equal('right')
    await a11yAudit()
    await inbox.unhover()
    await inbox.read('tooltip').should.equal('')
  })

  test('menu actions, with @showOnHover', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Content>
              <sidebar.Menu>
                <sidebar.MenuItem>
                  <sidebar.MenuButton>Projects</sidebar.MenuButton>
                  <sidebar.MenuAction data-case="always">
                    <Icon @icon={{Plus}} />
                    <span class="sr-only">Add</span>
                  </sidebar.MenuAction>
                </sidebar.MenuItem>
                <sidebar.MenuItem>
                  <sidebar.MenuButton>Archive</sidebar.MenuButton>
                  <sidebar.MenuAction @showOnHover={{true}} data-case="hover" aria-label="More" />
                </sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
          </sidebar.Sidebar>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    const [always, hover] = sidebar.elements('menu-action') as [HTMLElement, HTMLElement]
    await sidebar.classesOf(always).should.include('jn-sidebar-menu-action')
    await sidebar.attributeOf(always, 'data-slot').should.equal('sidebar-menu-action')
    await sidebar.attributeOf(always, 'data-sidebar').should.equal('menu-action')
    await sidebar.attributeOf(always, 'data-show-on-hover').should.be.null()
    await sidebar.attributeOf(hover, 'data-show-on-hover').should.equal('true')
    await sidebar.styleOf(always, 'opacity').should.equal('1')
    // md:opacity-0 until its item is hovered
    await sidebar.styleOf(hover, 'opacity').should.equal('0')
    await sidebar.styleOf(always, 'position').should.equal('absolute')
    const projects = sidebar.menuButton('Projects')
    // the button leaves room for its action (pe-8)
    await projects.styleOf('element', 'padding-right').should.equal('32px')
    await sidebar.locate(hover).focus()
    // focus within the item shows it
    await sidebar.styleOf(hover, 'opacity').should.equal('1')
    await a11yAudit()
  })

  test('menu buttons and actions are other components’ triggers', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Content>
              <sidebar.Menu>
                <Collapsible
                  @as="li"
                  @name="docs"
                  class="group/collapsible"
                  {{sidebar.menuItem}}
                  as |c|
                >
                  <sidebar.MenuButton {{c.trigger}}>Docs</sidebar.MenuButton>
                  <c.Content>
                    <sidebar.MenuSub>
                      <sidebar.MenuSubItem>
                        <sidebar.MenuSubButton href="/intro">Intro</sidebar.MenuSubButton>
                      </sidebar.MenuSubItem>
                    </sidebar.MenuSub>
                  </c.Content>
                </Collapsible>
                <sidebar.MenuItem>
                  <sidebar.MenuButton>Projects</sidebar.MenuButton>
                  <DropdownMenu @name="project" as |m|>
                    <sidebar.MenuAction {{m.trigger}}>
                      <span class="sr-only">More</span>
                    </sidebar.MenuAction>
                    <m.Content>
                      <m.Item>Edit Project</m.Item>
                    </m.Content>
                  </DropdownMenu>
                </sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
          </sidebar.Sidebar>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness()
    const docs = new CollapsibleHarness('docs')
    await docs.tagNameOf().should.equal('li')
    await docs.classesOf().should.include('jn-sidebar-menu-item')
    await docs.attributeOf('element', 'data-slot').should.equal('sidebar-menu-item')
    // the collapsible is still a menu item
    await the(sidebar.elements('menu-item')).should.have.length(2)
    const button = sidebar.menuButton('Docs')
    // the menu button is its trigger
    await docs.read('trigger').should.equal(button.element)
    await button.read('isExpanded').should.be.false()
    // closed, its submenu is hidden
    await sidebar.read('menuSubButtonLabels').should.eql([])
    await button.click()
    await docs.read('isOpen').should.be.true()
    await button.read('isExpanded').should.be.true()
    await sidebar.read('menuSubButtonLabels').should.eql(['Intro'])
    // the submenu stays the sidebar’s
    await the(sidebar.elements('menu-sub')).should.have.length(1)

    const project = sidebar.find(DropdownMenuHarness, 'project')
    await project.classesOf('trigger').should.include('jn-sidebar-menu-action')
    await project.open()
    await project.read('items').should.eql(['Edit Project'])
    await a11yAudit()
  })

  test('the modifiers make your own elements the parts', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar>
            <div {{sidebar.content}}>
              <ul {{sidebar.menu}}>
                <li {{sidebar.menuItem}}>
                  <a
                    href="/a"
                    data-case="modifier"
                    {{sidebar.menuButton isActive=true size="lg"}}
                  >A</a>
                  <sidebar.MenuButton
                    @as="a"
                    @isActive={{true}}
                    @size="lg"
                    href="/a"
                    data-case="component"
                  >A</sidebar.MenuButton>
                </li>
                <li {{sidebar.menuSubItem}}>
                  <a href="/b" data-case="modifier" {{sidebar.menuSubButton size="sm"}}>B</a>
                  <sidebar.MenuSubButton
                    @size="sm"
                    href="/b"
                    data-case="component"
                  >B</sidebar.MenuSubButton>
                </li>
              </ul>
            </div>
          </sidebar.Sidebar>
          <button type="button" {{sidebar.trigger}}>Menu</button>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    for (const kind of [SidebarMenuButtonHarness, SidebarMenuSubButtonHarness]) {
      const [modifier, component] = sidebar.findAll(kind)
      // ${kind.component}: the modifier renders what the component does
      await the(rendering(modifier!.element)).should.eql(rendering(component!.element))
    }
    await sidebar.classesOf(sidebar.slot('sidebar-content')).should.include('jn-sidebar-content')
    await sidebar.textOf('trigger').should.equal('Menu')
    await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('true')
    await sidebar.toggle()
    // your own trigger closes it
    await sidebar.read('isOpen').should.be.false()
    await sidebar.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await a11yAudit()
  })

  test('<UseSidebar> reaches the provider around it, as upstream’s useSidebar() does', async function () {
    await render(
      <template>
        <SidebarProvider @name="app" as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Content>
              <sidebar.Menu>
                <sidebar.MenuItem><sidebar.MenuButton>Home</sidebar.MenuButton></sidebar.MenuItem>
              </sidebar.Menu>
            </sidebar.Content>
          </sidebar.Sidebar>
          <sidebar.Inset>
            {{! As a routed page is, through the application's outlet: no block params. }}
            <RoutedPage />
          </sidebar.Inset>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new SidebarHarness('app')
    await fixture('state').textOf().should.equal('expanded desktop')
    await sidebar.attributeOf('trigger', 'data-test-jn-owner').should.equal(sidebar.element.id)
    await sidebar.toggle()
    // its Trigger is the provider’s
    await sidebar.read('isOpen').should.be.false()
    // and its state follows
    await fixture('state').textOf().should.equal('collapsed desktop')
    await fixture('toggle').locate().click()
    // toggleSidebar too
    await sidebar.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('a menu skeleton is 50 to 90% wide', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Menu>
              <sidebar.MenuItem><sidebar.MenuSkeleton @showIcon={{true}} /></sidebar.MenuItem>
              <sidebar.MenuItem><sidebar.MenuSkeleton /></sidebar.MenuItem>
            </sidebar.Menu>
          </sidebar.Sidebar>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    const [withIcon, plain] = sidebar.elements('menu-skeleton') as [HTMLElement, HTMLElement]
    await sidebar.classesOf(withIcon).should.include('jn-sidebar-menu-skeleton')
    await sidebar.classesOf(sidebar.skeletonPart(withIcon, 'icon')).should.include('jn-skeleton')
    await sidebar.locate(sidebar.skeletonPart(plain, 'icon')).should.be.absent()
    const text = sidebar.skeletonPart(plain, 'text')!
    const width = Number.parseFloat(text.style.getPropertyValue('--skeleton-width'))
    // ${width}%
    await the(width >= 50 && width < 90).should.be.true()
    // h-4
    await sidebar.styleOf(text, 'height').should.equal('16px')
    // h-8
    await sidebar.styleOf(withIcon, 'height').should.equal('32px')
    await a11yAudit()
  })

  test('the input is an Input sized for the sidebar', async function () {
    await render(
      <template>
        <SidebarProvider as |sidebar|>
          <sidebar.Sidebar>
            <sidebar.Header>
              <sidebar.Input @name="search" aria-label="Search" placeholder="Search" />
            </sidebar.Header>
          </sidebar.Sidebar>
        </SidebarProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    const input = sidebar.slot('sidebar-input')
    await sidebar.classesOf(input).should.include('jn-input')
    await sidebar.classesOf(input).should.include('jn-sidebar-input')
    await sidebar.attributeOf(input, 'data-test-jn').should.equal('input')
    await sidebar.attributeOf(input, 'data-sidebar').should.equal('input')
    // h-8
    await sidebar.styleOf(input, 'height').should.equal('32px')
    await a11yAudit()
  })

  test('right to left, logical sides flip', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <SidebarProvider as |sidebar|>
            <sidebar.Sidebar @side="right">
              <sidebar.Content>
                <sidebar.Group>
                  <sidebar.GroupLabel>المشاريع</sidebar.GroupLabel>
                  <sidebar.GroupAction aria-label="إضافة" />
                  <sidebar.Menu>
                    <sidebar.MenuItem>
                      <sidebar.MenuButton>الرئيسية</sidebar.MenuButton>
                      <sidebar.MenuSub>
                        <sidebar.MenuSubItem>
                          <sidebar.MenuSubButton href="#">فرعي</sidebar.MenuSubButton>
                        </sidebar.MenuSubItem>
                      </sidebar.MenuSub>
                    </sidebar.MenuItem>
                  </sidebar.Menu>
                </sidebar.Group>
              </sidebar.Content>
            </sidebar.Sidebar>
            <sidebar.Inset><sidebar.Trigger /></sidebar.Inset>
          </SidebarProvider>
        </DirectionProvider>
      </template>,
    )
    const sidebar = new Sidebar()
    // @side stays physical
    await sidebar.styleOf('container', 'right').should.equal('0px')
    // the group action sits at the inline end: end-3
    await sidebar.styleOf(sidebar.slot('sidebar-group-action'), 'left').should.equal('12px')
    const sub = sidebar.slot('sidebar-menu-sub')
    // the submenu’s line is on its start side
    await sidebar.styleOf(sub, 'border-right-width').should.equal('1px')
    await sidebar.styleOf(sub, 'border-left-width').should.equal('0px')
    // menu buttons start their text at the start
    await sidebar.menuButton('الرئيسية').styleOf('element', 'text-align').should.equal('start')
    // the trigger’s icon mirrors
    await sidebar.styleOf('triggerIcon', 'rotate').should.equal('180deg')
    await a11yAudit()
  })
})
