import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppShell, SidebarProvider } from '@ember-joinery/ember'
import {
  AppShellHarness,
  pseudoTranslator,
  setupTranslator,
  the,
} from '@ember-joinery/test-support'
import { Nav } from 'test-app/tests/helpers/harnesses/components/app-shell'

module('Integration | components | app-shell', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders each region as a landmark, in a grid', async function () {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Header>Acme</shell.Header>
          <shell.Sidebar><a href="#home">Home</a></shell.Sidebar>
          <shell.Main><h1>Dashboard</h1></shell.Main>
          <shell.Aside>Activity</shell.Aside>
          <shell.Footer>Status</shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    await shell.tagNameOf('element').should.equal('div')
    await shell.attributeOf('element', 'data-jn-app-shell').should.not.be.null()
    await shell.attributeOf('element', 'data-layout').should.equal('default')
    await shell.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await shell.attributeOf('element', 'data-fullscreen').should.be.null()
    await shell.read('layout').should.equal('default')
    await shell.read('isFullscreen').should.be.false()
    await shell.styleOf('element', 'display').should.equal('grid')

    await shell.tagNameOf('header').should.equal('header')
    await shell.textOf('header').should.equal('Acme')
    await shell.tagNameOf('sidebar').should.equal('nav')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Main')
    await shell.tagNameOf('main').should.equal('main')
    await shell.attributeOf('main', 'tabindex').should.equal('-1')
    await shell.tagNameOf('aside').should.equal('aside')
    await shell.attributeOf('aside', 'aria-label').should.equal('Details')
    await shell.tagNameOf('footer').should.equal('footer')
    await shell.textOf('footer').should.equal('Status')

    const header = await shell.boxOf('header')
    const sidebar = await shell.boxOf('sidebar')
    const main = await shell.boxOf('main')
    const aside = await shell.boxOf('aside')
    // the header is over the content
    await the(header.bottom).should.not.be.above(main.top + 1)
    // the sidebar is before it
    await the(sidebar.right).should.not.be.above(main.left + 1)
    // the aside is after it
    await the(aside.left).should.not.be.below(main.right - 1)
    // the footer is the last row (it sticks to the bottom of a short window, over the content)
    await shell.styleOf('footer', 'grid-row-start').should.equal('footer')
    // the sidebar starts under the header
    await the(sidebar.top).should.not.be.below(header.bottom - 1)
    // the header sticks
    await shell.styleOf('header', 'position').should.equal('sticky')
    // the footer sticks
    await shell.styleOf('footer', 'position').should.equal('sticky')
    await a11yAudit()
  })

  test('it renders only the regions it is given', async function () {
    await render(
      <template>
        <AppShell as |shell|>
          <shell.Main>Content</shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    await shell.read('has', 'main').should.be.true()
    await shell.read('has', 'header').should.be.false()
    await shell.read('has', 'sidebar').should.be.false()
    await shell.read('has', 'aside').should.be.false()
    await shell.read('has', 'footer').should.be.false()
    const top = await shell.styleOf('element', '--jn-app-shell-top')
    // no header takes no room
    await the(top.trim()).should.equal('0px')
    await a11yAudit()
  })

  test('the alt layout runs the sidebar the full height, beside the header', async function () {
    await render(
      <template>
        <AppShell @layout="alt" as |shell|>
          <shell.Header>Acme</shell.Header>
          <shell.Sidebar><a href="#home">Home</a></shell.Sidebar>
          <shell.Main>Content</shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    await shell.read('layout').should.equal('alt')
    const sidebar = await shell.boxOf('sidebar')
    const header = await shell.boxOf('header')
    // the sidebar starts where the header does
    await the(Math.abs(sidebar.top - header.top)).should.not.be.above(1)
    // and is beside it
    await the(sidebar.right).should.not.be.above(header.left + 1)
    await a11yAudit()
  })

  test('fullscreen fills the window, and its content scrolls under the bars', async function () {
    await render(
      <template>
        <AppShell @fullscreen={{true}} as |shell|>
          <shell.Header>Acme</shell.Header>
          <shell.Main><div style="height: 3000px">Long</div></shell.Main>
          <shell.Footer>Tabs</shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    await shell.read('isFullscreen').should.be.true()
    // the shell does not scroll
    await shell.styleOf('element', 'overflow').should.equal('hidden')
    // the content does
    await shell.styleOf('main', 'overflow-y').should.equal('auto')
    // so it is in the tab order, for the keyboard to scroll it
    await shell.attributeOf('main', 'tabindex').should.equal('0')
    // and has more than fits
    await the(shell.main.scrollHeight).should.be.above(shell.main.clientHeight)
    const main = await shell.boxOf('main')
    // the content runs under the header
    await the(Math.abs(main.top - (await shell.boxOf('header')).top)).should.not.be.above(1)
    // and under the footer
    await the(Math.abs(main.bottom - (await shell.boxOf('footer')).bottom)).should.not.be.above(1)
    // padded by the header's height
    await shell.styleOf('main', 'padding-top').should.equal(await shell.styleOf('header', 'height'))
    await a11yAudit()
  })

  test('the skip link moves focus to the content', async function () {
    await render(
      <template>
        <AppShell as |shell|>
          <shell.Header><a href="#one">One</a></shell.Header>
          <shell.Main><h1>Dashboard</h1></shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    await shell.read('skipLinkLabel').should.equal('Skip to main content')
    // it is the first thing in the shell
    await the(shell.element.firstElementChild).should.equal(shell.skipLink)
    await shell.attributeOf('skipLink', 'href').should.equal(`#${shell.main.id}`)
    await shell.read('mainHasFocus').should.be.false()
    await shell.skipToMain()
    await shell.read('mainHasFocus').should.be.true()
    await a11yAudit()
  })

  test('@skipLink={{false}} leaves it out, and @skipLinkLabel words it', async function () {
    await render(
      <template>
        <AppShell @name="none" @skipLink={{false}} as |shell|>
          <shell.Main>One</shell.Main>
        </AppShell>
        <AppShell @name="worded" @skipLinkLabel="Jump to content" as |shell|>
          <shell.Main>Two</shell.Main>
        </AppShell>
      </template>,
    )
    await new AppShellHarness('none').read('skipLinkLabel').should.equal('')
    await new AppShellHarness('worded').read('skipLinkLabel').should.equal('Jump to content')
  })

  test('its bars are materials, and its panes can be', async function () {
    await render(
      <template>
        <AppShell as |shell|>
          <shell.Header @scrollEdge="soft">Acme</shell.Header>
          <shell.Sidebar @material={{true}} @label="Sections">Nav</shell.Sidebar>
          <shell.Main>Content</shell.Main>
          <shell.Aside>Plain</shell.Aside>
          <shell.Footer @material={{false}} @scrollEdge="none">Status</shell.Footer>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    await shell.classesOf('header').should.include('jn-material')
    await shell.attributeOf('header', 'data-material').should.equal('bar')
    await shell.attributeOf('header', 'data-scroll-edge').should.equal('soft')
    await shell.classesOf('sidebar').should.include('jn-material')
    await shell.attributeOf('sidebar', 'data-material').should.equal('sidebar')
    await shell.attributeOf('sidebar', 'data-material-blending').should.equal('behind-window')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Sections')
    await shell.classesOf('aside').should.not.include('jn-material')
    await shell.classesOf('footer').should.not.include('jn-material')
    await shell.attributeOf('footer', 'data-scroll-edge').should.be.null()
    await a11yAudit()
  })

  test('right to left, the sidebar is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <AppShell as |shell|>
            <shell.Sidebar><a href="#home">الرئيسية</a></shell.Sidebar>
            <shell.Main>المحتوى</shell.Main>
            <shell.Aside>تفاصيل</shell.Aside>
          </AppShell>
        </DirectionProvider>
      </template>,
    )
    const shell = new AppShellHarness()
    const main = await shell.boxOf('main')
    // the sidebar is on the right
    await the((await shell.boxOf('sidebar')).left).should.not.be.below(main.right - 1)
    // the aside is on the left
    await the((await shell.boxOf('aside')).right).should.not.be.above(main.left + 1)
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <AppShell as |shell|>
              <shell.Header>العنوان</shell.Header>
              <shell.Sidebar><a href="#home">الرئيسية</a></shell.Sidebar>
              <shell.Main>المحتوى</shell.Main>
              <shell.Aside>تفاصيل</shell.Aside>
              <shell.Footer>الحالة</shell.Footer>
            </AppShell>
          </div>
        </DirectionProvider>
      </template>,
    )
    const shell = new AppShellHarness()
    for (const bar of ['header', 'footer'] as const) {
      await shell.styleOf(bar, 'padding-left').should.equal('40px')
      await shell.styleOf(bar, 'padding-right').should.equal('0px')
    }
    // the aside is on the left
    await shell.styleOf('aside', 'padding-left').should.equal('40px')
    await shell.styleOf('aside', 'padding-right').should.equal('0px')
    // the sidebar is on the right
    await shell.styleOf('sidebar', 'padding-left').should.equal('0px')
    await shell.styleOf('sidebar', 'padding-right').should.equal('0px')
    await shell.styleOf('skipLink', 'margin-left').should.equal('40px')
    await shell.styleOf('skipLink', 'margin-right').should.equal('0px')
    await a11yAudit()
  })

  test("Joinery's Sidebar in the sidebar region starts under the header", async function () {
    await render(
      <template>
        <SidebarProvider @name="nav" @cookieName={{false}} as |s|>
          <AppShell as |shell|>
            <shell.Header><s.Trigger /></shell.Header>
            <shell.Sidebar @material={{true}}>
              <s.Sidebar>
                <s.Content>Links</s.Content>
              </s.Sidebar>
            </shell.Sidebar>
            <shell.Main>Content</shell.Main>
          </AppShell>
        </SidebarProvider>
      </template>,
    )
    const shell = new AppShellHarness()
    const nav = new Nav('nav')
    // the fixed sidebar starts below the header
    await nav.styleOf('container', 'top').should.equal(await shell.styleOf('header', 'height'))
    // and the content is beside it
    await the((await shell.boxOf('main')).left).should.not.be.below(
      (await nav.boxOf('container')).right - 1,
    )
    // in a material region, the Sidebar's panel draws no fill over the material
    await nav.styleOf('inner', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      await render(
        <template>
          <AppShell as |shell|>
            <shell.Sidebar>⟦nav⟧</shell.Sidebar>
            <shell.Main>⟦content⟧</shell.Main>
            <shell.Aside>⟦aside⟧</shell.Aside>
          </AppShell>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
