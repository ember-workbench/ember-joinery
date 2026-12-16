import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, render, settled, triggerKeyEvent, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShell,
  RailAction,
  RailButton,
  RailTabs,
  ShellPage,
  ShellStack,
  ShellToolbarItems,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  POSTURE_INPUTS as P,
  RailActionHarness,
  RailTabsHarness,
  ShellPageHarness,
  ShellStackHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import { cssBox as box } from 'test-app/tests/helpers/harnesses/components/shell'

const POSTS = ['Pilot Coffee', 'Cafe Ojo', 'Sam James']

/** The pages that are open, as an app with no router keeps them. */
class App {
  @tracked tab = 'posts'
  @tracked post: string | undefined
  @tracked photos = false
  @tracked cafe: string | undefined
  /** Whether the post has its data: until then its page shows a placeholder. */
  @tracked loaded = true
  /** Whether the placeholder is a page of its own, as a loading route is. */
  @tracked loadingPage = false

  setTab = (tab: string): void => {
    this.tab = tab
  }
  openPost = (post: string): void => {
    this.post = post
  }
  closePost = (): void => {
    this.post = undefined
    this.photos = false
  }
  openPhotos = (): void => {
    this.photos = true
  }
  closePhotos = (): void => {
    this.photos = false
  }
  openCafe = (cafe: string): void => {
    this.cafe = cafe
  }
  closeCafe = (): void => {
    this.cafe = undefined
  }
}

const is = (a: string, b: string) => a === b

/** A studio with two sections: each has a stack. Posts go three pages deep. */
const Studio: TOC<{ Args: { app: App } }> = <template>
  <AppShell @name="app" @fullscreen={{true}} as |shell|>
    <shell.Toolbar><RailButton @name="menu" @label="Menu" /></shell.Toolbar>
    <shell.Main>
      <ShellToolbarItems>
        <RailTabs
          @name="sections"
          @label="Sections"
          @value={{@app.tab}}
          @onValueChange={{@app.setTab}}
          as |tabs|
        >
          <tabs.Tab @value="posts" @label="Posts" />
          <tabs.Tab @value="cafes" @label="Cafes" />
        </RailTabs>
        <RailAction @name="camera" @label="Camera" />
      </ShellToolbarItems>
      <ShellStack @name="posts" @active={{is @app.tab "posts"}}>
        <ShellPage @name="posts" @title="Posts">
          {{#each POSTS as |post|}}
            <button type="button" {{on "click" (fn @app.openPost post)}}>{{post}}</button>
          {{/each}}
          <div style="height: 2000px"></div>
        </ShellPage>
        {{#if @app.post}}
          {{#if @app.loadingPage}}
            <ShellPage @name="loading" @title={{@app.post}} @onBack={{@app.closePost}}>
              <p>Loading</p>
            </ShellPage>
          {{else}}
            <ShellPage @name="post" @title={{@app.post}} @onBack={{@app.closePost}}>
              <div style="height: 600px"></div>
              {{#if @app.loaded}}
                <button type="button" {{on "click" @app.openPhotos}}>Photos</button>
              {{else}}
                <p>Loading</p>
              {{/if}}
              <div style="height: 2000px"></div>
            </ShellPage>
          {{/if}}
          {{#if @app.photos}}
            <ShellPage @name="photos" @title="Photos" @onBack={{@app.closePhotos}}>
              <p>Six photos</p>
            </ShellPage>
          {{/if}}
        {{/if}}
      </ShellStack>
      <ShellStack @name="cafes" @active={{is @app.tab "cafes"}}>
        <ShellPage @name="cafes" @title="Cafes">
          <button type="button" {{on "click" (fn @app.openCafe "Rooster")}}>Rooster</button>
        </ShellPage>
        {{#if @app.cafe}}
          <ShellPage @name="cafe" @title={{@app.cafe}} @onBack={{@app.closeCafe}}>
            <p>Three posts</p>
          </ShellPage>
        {{/if}}
      </ShellStack>
    </shell.Main>
  </AppShell>
</template>

/** The stack of a section of the studio: its rows, and where focus is. */
class Section extends ShellStackHarness {
  /** Presses the row with this text in the page on top. */
  async open(text: string): Promise<void> {
    const row = [...this.top.element.querySelectorAll('button')].find(
      button => button.textContent.trim() === text,
    )
    if (!row) throw new Error(`no row "${text}" in ${this}`)
    await click(row)
  }

  /** The text of the element that has focus. */
  get focusedText(): string {
    return (this.element.ownerDocument.activeElement?.textContent ?? '').trim()
  }

  /** How the page on top moves: its `data-motion`, or `null`. */
  get topMotion(): string | null {
    return this.top.element.getAttribute('data-motion')
  }
}

const LAYOUT = /^(top|right|bottom|left|inset|width|height|margin|padding|border)/

module('Integration | components | shell stack | closed in portrait', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('a row pushes a page: it comes from the right, Back takes the place of Menu, and focus goes to its heading', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const shell = new AppShellHarness('app')
    const rail = shell.shellToolbar
    const posts = new Section('posts')
    // at the root: Menu, and no Back
    await the(posts.depth).should.equal(0)
    await the(rail.setControlNames()).should.eql(['Menu', 'Sections', 'Camera'])
    await the(rail.backControl).should.be.null()
    await the(posts.top.backControl).should.be.null()
    const camera = box(new RailActionHarness('camera').element)

    await posts.open('Pilot Coffee')
    await the(posts.titles).should.eql(['Posts', 'Pilot Coffee'])
    await the(posts.depth).should.equal(1)
    // it moves in with a transform, and no layout
    await the(posts.topMotion).should.equal('push')
    await the(shell.animatedProperties.includes('transform')).should.be.true()
    await the(shell.animatedProperties.filter(name => LAYOUT.test(name))).should.eql([])
    // Back is a real button in the place of Menu, named for the page before
    await rail.tagNameOf('backControl').should.equal('button')
    await the(rail.setControlNames()).should.eql(['Back to Posts', 'Sections', 'Camera'])
    // the other controls of the rail do not move or animate
    await the(rail.animatedProperties).should.eql([])
    await the(box(new RailActionHarness('camera').element)).should.eql(camera)
    // the name of the page before is over the title, and is a Back control
    await the(posts.top.previousTitle).should.equal('Posts')
    await the(posts.top.backLabel).should.equal('Back to Posts')
    // focus is on the heading of the pushed page
    await the(posts.top.hasHeadingFocus).should.be.true()
    // the page under it is inert, and hidden when the new page is in its place
    const [root] = posts.pages
    await the(root!.isCovered).should.be.true()
    await posts.moved()
    await the(root!.isVisible).should.be.false()
    await a11yAudit()
  })

  test('Back pops one page: it goes out to the right, the page under it keeps its scroll position, and focus goes back to the row', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const rail = new AppShellHarness('app').shellToolbar
    const posts = new Section('posts')
    await posts.open('Pilot Coffee')
    const post = new ShellPageHarness('post')
    post.scrollTo(300)
    await posts.open('Photos')
    await the(posts.titles).should.eql(['Posts', 'Pilot Coffee', 'Photos'])
    await the(rail.setControlNames()[0]).should.equal('Back to Pilot Coffee')
    await posts.moved()

    // The page that goes stays for the time of its motion.
    const back = rail.back()
    await waitUntil(() => posts.leaving !== null)
    await the(posts.leaving!.inert).should.be.true()
    await posts.styleOf(posts.leaving!, 'animation-name').should.equal('jn-shell-page-out')
    await back
    await the(posts.leaving).should.be.null()
    await the(posts.titles).should.eql(['Posts', 'Pilot Coffee'])
    // the page that shows is where it was
    await the(post.scrollTop).should.equal(300)
    await the(post.isCovered).should.be.false()
    await the(post.isVisible).should.be.true()
    // focus is on the row that pushed the page
    await the(posts.focusedText).should.equal('Photos')

    // The Back control over the title goes back too. At the root, Menu comes back.
    await posts.back()
    await the(posts.titles).should.eql(['Posts'])
    await the(rail.backControl).should.be.null()
    await the(rail.setControlNames()).should.eql(['Menu', 'Sections', 'Camera'])
    await the(posts.focusedText).should.equal('Pilot Coffee')
    await a11yAudit()
  })

  test('each section keeps its stack, and the chosen tab again goes to the root', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const rail = new AppShellHarness('app').shellToolbar
    const tabs = new RailTabsHarness('sections')
    const posts = new Section('posts')
    const cafes = new Section('cafes')
    await posts.open('Pilot Coffee')
    await posts.open('Photos')

    await tabs.select('Cafes')
    // the other section is at its root, with Menu
    await the(cafes.isActive).should.be.true()
    await the(posts.isActive).should.be.false()
    await the(cafes.depth).should.equal(0)
    await the(rail.backControl).should.be.null()
    await the(rail.setControlNames()[0]).should.equal('Menu')

    await tabs.select('Posts')
    // the stack of Posts is as it was left
    await the(posts.titles).should.eql(['Posts', 'Pilot Coffee', 'Photos'])
    await the(rail.setControlNames()[0]).should.equal('Back to Pilot Coffee')

    await tabs.select('Posts')
    // the chosen tab again: the root
    await the(posts.titles).should.eql(['Posts'])
    await the(rail.backControl).should.be.null()
    await a11yAudit()
  })

  test('Escape does not pop a page', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const posts = new Section('posts')
    await posts.open('Pilot Coffee')
    await triggerKeyEvent(document.activeElement!, 'keydown', 'Escape')
    await the(posts.titles).should.eql(['Posts', 'Pilot Coffee'])
    await a11yAudit()
  })

  test('a pushed page shows a placeholder at once, and does not move again when its content comes', async function () {
    const app = new App()
    app.loaded = false
    app.loadingPage = true
    await render(<template><Studio @app={{app}} /></template>)
    const posts = new Section('posts')
    await posts.open('Pilot Coffee')
    // the placeholder page is pushed
    await the(posts.topMotion).should.equal('push')
    await posts.top.textOf().should.include('Loading')
    await posts.moved()

    // The page with the data takes the place of the placeholder page, as a route does.
    app.loadingPage = false
    await settled()
    await the(posts.titles).should.eql(['Posts', 'Pilot Coffee'])
    await the(posts.topMotion).should.be.null()
    await the(posts.leaving).should.be.null()
    // The content of a page comes later too, in the same page.
    app.loaded = true
    await settled()
    await posts.top.textOf().should.include('Photos')
    await the(posts.topMotion).should.be.null()
    await a11yAudit()
  })
})

module('Integration | components | shell stack | open in landscape', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.openLandscape)

  test('Back comes into the rail over the main action, and the menu button stays on the page', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const rail = new AppShellHarness('app').shellToolbar
    const posts = new Section('posts')
    await posts.open('Pilot Coffee')
    await the(rail.setControlNames()).should.eql(['Back to Posts', 'Menu', 'Sections', 'Camera'])
    const back = box(rail.backControl!)
    const camera = box(new RailActionHarness('camera').element)
    // in the strip, over the main action
    await the(back.left > box(posts.element).right - 1).should.be.true()
    await the(back.bottom <= camera.top).should.be.true()
    await rail.back()
    await the(rail.setControlNames()).should.eql(['Menu', 'Sections', 'Camera'])
    await a11yAudit()
  })
})

module('Integration | components | shell stack | a phone with no strip', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.phone)

  test('Back floats in the place of Menu', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const rail = new AppShellHarness('app').shellToolbar
    const posts = new Section('posts')
    const menu = box(rail.setControls()[0]!)
    await posts.open('Pilot Coffee')
    await the(rail.setControlNames()[0]).should.equal('Back to Posts')
    await the(box(rail.backControl!)).should.eql(menu)
    await rail.back()
    await the(posts.titles).should.eql(['Posts'])
    await a11yAudit()
  })
})

module('Integration | components | shell stack | a desktop', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.desktop)

  test('Back is in the page', async function () {
    const app = new App()
    await render(<template><Studio @app={{app}} /></template>)
    const shell = new AppShellHarness('app')
    const posts = new Section('posts')
    await posts.open('Pilot Coffee')
    await the(shell.hasShellToolbar).should.be.false()
    await the(posts.top.backLabel).should.equal('Back to Posts')
    await posts.back()
    await the(posts.titles).should.eql(['Posts'])
    await the(posts.focusedText).should.equal('Pilot Coffee')
    await a11yAudit()
  })
})
