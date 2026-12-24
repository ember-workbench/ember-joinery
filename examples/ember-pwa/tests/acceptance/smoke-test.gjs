import { module, test } from 'qunit'
import { currentURL, visit, waitUntil } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AppShellHarness,
  ButtonHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  PullToRefreshHarness,
  SwitchHarness,
  TabBarHarness,
  TitleBarHarness,
  the,
} from '@ember-joinery/test-support'
import { applyAppearance, loadAppearance } from 'ember-pwa/appearance'
import { HtmlFileHarness, PageHarness } from '../helpers/harnesses'

const STORAGE_KEY = 'ember-pwa:appearance'
const root = document.documentElement

module('Acceptance | the phone shell', function (hooks) {
  setupApplicationTest(hooks)

  // Each test starts with the default appearance: glass, with full transparency.
  const reset = () => {
    localStorage.removeItem(STORAGE_KEY)
    applyAppearance(loadAppearance())
  }
  hooks.beforeEach(reset)
  hooks.afterEach(reset)

  test('the tabs change the route', async function () {
    await visit('/')
    const shell = new AppShellHarness('app')
    const tabs = new TabBarHarness('tabs')

    // the shell fills the window
    await shell.read('isFullscreen').should.be.true()
    // a browser tab has no title bar of its own
    await shell.read('has', 'header').should.be.false()
    await tabs.read('labels').should.eql(['Inbox', 'Library', 'Settings'])
    await tabs.read('current').should.equal('Inbox')
    await new NavigationBarHarness('inbox').read('title').should.equal('Inbox')
    await new NavigationBarHarness('inbox').read('hasLargeTitle').should.be.true()

    await tabs.select('Library')
    await the(currentURL()).should.equal('/library')
    await tabs.read('current').should.equal('Library')
    await new NavigationBarHarness('library').read('title').should.equal('Library')

    await tabs.select('Settings')
    await the(currentURL()).should.equal('/settings')
    await tabs.read('current').should.equal('Settings')
    await new NavigationBarHarness('settings').read('title').should.equal('Settings')

    await a11yAudit()
  })

  test('the stack pushes and pops with the router', async function () {
    await visit('/library')
    const page = new PageHarness()
    const stack = new NavigationStackHarness('library')
    const bar = new NavigationBarHarness('library')

    await stack.read('depth').should.equal(0)
    await stack.read('canGoBack').should.be.false()
    // the first screen has no back button
    await stack.read('backButton').should.be.null()
    await bar.read('hasLargeTitle').should.be.true()

    await page.locate('forestLink').click()
    await the(currentURL()).should.equal('/library/forest')
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('push')
    await bar.read('title').should.equal('Forest')
    await bar.read('hasLargeTitle').should.be.false()
    // the tab stays current
    await new TabBarHarness('tabs').read('current').should.equal('Library')
    await a11yAudit()

    await stack.back()
    await the(currentURL()).should.equal('/library')
    await stack.read('depth').should.equal(0)
    await stack.read('direction').should.equal('pop')
    await bar.read('title').should.equal('Library')

    // A deep link starts on the detail screen, and the back button still has a place to go.
    await visit('/library/city')
    await stack.read('depth').should.equal(1)
    await stack.back()
    await the(currentURL()).should.equal('/library')
  })

  test('the Refresh button and the pull gesture refresh the list', async function () {
    await visit('/')
    const page = new PageHarness()
    const feed = new PullToRefreshHarness('inbox')
    const idle = () => waitUntil(() => !feed.isRefreshing, { timeout: 5000 })

    // the shell's content scrolls, not the list
    await feed.attributeOf('element', 'data-scroll').should.equal('element')
    await page.read('messageCount').should.equal(3)

    await new ButtonHarness('refresh').click()
    await feed.read('isRefreshing').should.be.true()
    await feed.read('announcement').should.equal('Refreshing')
    await idle()
    // the button refreshes
    await page.read('messageCount').should.equal(4)

    await feed.refresh()
    await idle()
    // the pull refreshes
    await page.read('messageCount').should.equal(5)

    await a11yAudit()
  })

  test('the settings change the materials, and the browser keeps them', async function () {
    await visit('/settings')
    const page = new PageHarness()
    const surface = page.tabBarSurface
    const before = () => page.styleOf(surface, 'content', '::before')
    const glass = new SwitchHarness('glass')
    const reduce = new SwitchHarness('reduce-transparency')

    // glass is on at the start
    await the(root.dataset.jnMaterial).should.equal('glass')
    await glass.read('isChecked').should.be.true()
    await reduce.read('isChecked').should.be.false()
    // the tab bar is glass
    await before().should.not.equal('none')

    await reduce.toggle()
    await the(root.dataset.jnTransparency).should.equal('reduced')
    // the tab bar is opaque
    await before().should.equal('none')
    await the(JSON.parse(localStorage.getItem(STORAGE_KEY)).reduceTransparency).should.be.true()
    // the next start reads the setting
    await the(loadAppearance().reduceTransparency).should.be.true()
    await a11yAudit()

    await reduce.toggle()
    await the(root.dataset.jnTransparency).should.be.undefined()
    await before().should.not.equal('none')

    await glass.toggle()
    await the(root.dataset.jnMaterial).should.be.undefined()
    // the tab bar is opaque with glass off
    await before().should.equal('none')
    await the(loadAppearance().glass).should.be.false()
  })

  test('an installed desktop app has a title bar beside the window controls', async function () {
    // Chrome has the overlay only in an installed app, so the test gives the page one.
    Object.defineProperty(navigator, 'windowControlsOverlay', {
      configurable: true,
      value: Object.assign(new EventTarget(), { visible: true }),
    })
    try {
      await visit('/')
      await new AppShellHarness('app').read('has', 'header').should.be.true()
      const bar = new TitleBarHarness('window')
      await bar.read('controls').should.equal('overlay')
      // the user moves the window with it
      await bar.read('isDraggable').should.be.true()
      await a11yAudit()
    } finally {
      delete navigator.windowControlsOverlay
    }
  })
})

module('The files that make the app installable', function () {
  test('index.html has the viewport, the manifest link and the theme colours', async function () {
    const html = await (await fetch('/index.html')).text()
    const page = new HtmlFileHarness(new DOMParser().parseFromString(html, 'text/html'))

    await page.read('viewport').should.include('viewport-fit=cover')
    await page.attributeOf('manifestLink', 'href').should.equal('/manifest.webmanifest')
    await page.attributeOf('element', 'data-jn-material').should.equal('glass')
    await page.read('themeColorCount').should.equal(2)
    await page.read('mobileWebAppCapable').should.equal('yes')
    await page.read('appleMobileWebAppCapable').should.equal('yes')
  })

  test('the manifest has the fields that a browser needs to install the app', async function () {
    const manifest = await (await fetch('/manifest.webmanifest')).json()

    await the(Boolean(manifest.name)).should.be.true()
    await the(Boolean(manifest.short_name)).should.be.true()
    await the(manifest.display).should.equal('standalone')
    await the(manifest.display_override).should.eql(['window-controls-overlay', 'standalone'])
    await the(manifest.start_url).should.equal('/')
    await the(manifest.scope).should.equal('/')
    await the(Boolean(manifest.theme_color)).should.be.true()
    await the(Boolean(manifest.background_color)).should.be.true()
    await the(manifest.icons.map(icon => [icon.sizes, icon.purpose])).should.eql([
      ['any', 'any'],
      ['any', 'maskable'],
    ])
    for (const icon of manifest.icons) {
      const response = await fetch(icon.src)
      // the icon file is there
      await the(response.ok).should.be.true()
    }
  })

  test('the service worker is there, and it starts a new version only on a message', async function () {
    const source = await (await fetch('/sw.js')).text()
    const calls = source.match(/skipWaiting\(\)/g) ?? []
    // one call to skipWaiting
    await the(calls).should.have.length(1)
    await the(/addEventListener\('message'[^]*?skipWaiting\(\)/.test(source)).should.be.true()
    await the(/addEventListener\('install'[^)]*skipWaiting/.test(source)).should.be.false()
  })
})
