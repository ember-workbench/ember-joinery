import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { ScrolledBar } from 'test-app/tests/helpers/harnesses/components/navigation-bar'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  AppShell,
  Button,
  NavigationBar,
  NavigationBarLargeTitle,
  NavigationStack,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  NavigationBarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'

const box = (element: Element) => element.getBoundingClientRect()

/** How much the test container is scaled: a measured distance divided by it is a CSS length. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return box(container).width / container.offsetWidth
}

/** Two frames: a scroll-driven animation takes the new scroll position in the next frame. */
const frames = () =>
  new Promise<void>(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve())))

/** The text of the focused element, with its white space collapsed. */
const focusedText = () => (document.activeElement?.textContent ?? '').replace(/\s+/g, ' ').trim()

module('Integration | components | navigation-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a sticky header bar with its parts', async function () {
    await render(
      <template>
        <NavigationBar @name="contacts" as |bar|>
          <bar.Leading><Button @variant="ghost" @size="sm">Back</Button></bar.Leading>
          <bar.Title>Contacts</bar.Title>
          <bar.Trailing><Button @variant="ghost" @size="sm">Add</Button></bar.Trailing>
        </NavigationBar>
      </template>,
    )
    const bar = new NavigationBarHarness('contacts')
    await bar.tagNameOf('element').should.equal('header')
    await bar.classesOf('element').should.include('jn-navigation-bar')
    await bar.classesOf('element').should.include('jn-material')
    await bar.attributeOf('element', 'data-slot').should.equal('navigation-bar')
    await bar.attributeOf('element', 'data-material').should.equal('bar')
    await bar.attributeOf('element', 'data-scroll-edge').should.equal('soft')
    await bar.attributeOf('element', 'data-large-title').should.be.null()
    await bar.read('title').should.equal('Contacts')
    await bar.tagNameOf('titleElement').should.equal('h1')
    await bar.attributeOf('titleElement', 'data-slot').should.equal('navigation-bar-title')
    await bar.textOf('leading').should.equal('Back')
    await bar.textOf('trailing').should.equal('Add')
    await bar.read('hasLargeTitle').should.be.false()
    await bar.read('largeTitle').should.equal('')

    await bar.read('isSticky').should.be.true()
    await bar.styleOf('element', 'position').should.equal('sticky')
    await bar.styleOf('element', 'top').should.equal('0px')
    // 2.75rem tall
    await bar.styleOf('element', 'height').should.equal('44px')
    await bar.styleOf('titleElement', 'font-size').should.equal('17px')
    await bar.styleOf('titleElement', 'font-weight').should.equal('600')
    await bar.styleOf('titleElement', 'text-overflow').should.equal('ellipsis')
    await bar.styleOf('titleElement', 'opacity').should.equal('1')

    const middle = (element: Element) => (box(element).left + box(element).right) / 2
    // the title is in the centre
    await the(
      Math.abs(middle(bar.titleElement!) - middle(bar.element)) / scale() <= 1,
    ).should.be.true()
    // leading is before it
    await the(box(bar.leading!).right <= box(bar.titleElement!).left + 1).should.be.true()
    // trailing is after it
    await the(box(bar.trailing!).left >= box(bar.titleElement!).right - 1).should.be.true()

    await tab()
    // Tab goes through the bar in order
    await the(focusedText()).should.equal('Back')
    await tab()
    await the(focusedText()).should.equal('Add')
    await a11yAudit()
  })

  test('the title stays in the centre with one side only, and a long title truncates', async function () {
    await render(
      <template>
        <div style="width: 320px">
          <NavigationBar as |bar|>
            <bar.Title @as="h2">A very long title that does not fit in a bar this narrow</bar.Title>
            <bar.Trailing><Button @variant="ghost" @size="sm">Done</Button></bar.Trailing>
          </NavigationBar>
        </div>
      </template>,
    )
    const bar = new NavigationBarHarness()
    await bar.tagNameOf('titleElement').should.equal('h2')
    await bar.read('leading').should.be.null()
    // it truncates
    await the(bar.titleElement!.scrollWidth > bar.titleElement!.clientWidth).should.be.true()
    // and keeps off the end
    await the(box(bar.trailing!).left >= box(bar.titleElement!).right - 1).should.be.true()
    await the(box(bar.trailing!).right <= box(bar.element).right + 1).should.be.true()
    await a11yAudit()
  })

  test('@scrollEdge sets the edge, and none takes it away', async function () {
    await render(
      <template>
        <NavigationBar @name="hard" @scrollEdge="hard" as |bar|>
          <bar.Title>Hard</bar.Title>
        </NavigationBar>
        {{! In an article, the second header is not a second banner landmark. }}
        <article>
          <NavigationBar @name="none" @scrollEdge="none" as |bar|>
            <bar.Title @as="h2">None</bar.Title>
          </NavigationBar>
        </article>
      </template>,
    )
    const hard = new NavigationBarHarness('hard')
    await hard.attributeOf('element', 'data-scroll-edge').should.equal('hard')
    await hard.styleOf('element', 'border-bottom-width').should.equal('1px')
    await new NavigationBarHarness('none')
      .attributeOf('element', 'data-scroll-edge')
      .should.be.null()
    await a11yAudit()
  })

  test('it keeps clear of the safe areas', async function () {
    await render(
      <template>
        <div style="--jn-safe-top: 47px; --jn-safe-left: 44px; --jn-safe-right: 34px">
          <NavigationBar as |bar|>
            <bar.Leading>Back</bar.Leading>
            <bar.Title>Contacts</bar.Title>
          </NavigationBar>
        </div>
      </template>,
    )
    const bar = new NavigationBarHarness()
    await bar.styleOf('element', 'padding-top').should.equal('47px')
    // the bar and the safe area
    await bar.styleOf('element', 'height').should.equal('91px')
    // the left safe area and 0.5rem
    await bar.styleOf('element', 'padding-left').should.equal('52px')
    await bar.styleOf('element', 'padding-right').should.equal('42px')
    await a11yAudit()
  })

  test('a large title: one heading, and the inline title shows as it scrolls under the bar', async function () {
    await render(
      <template>
        <div data-scroller style="height: 300px; overflow: auto" tabindex="0">
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Title>Contacts</bar.Title>
          </NavigationBar>
          <NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
          <div style="height: 1200px">Everyone</div>
        </div>
      </template>,
    )
    const bar = new ScrolledBar()
    await bar.read('hasLargeTitle').should.be.true()
    await bar.attributeOf('element', 'data-large-title').should.not.be.null()
    await bar.read('largeTitle').should.equal('Contacts')
    await bar.tagNameOf('largeTitleElement').should.equal('div')
    await bar.attributeOf('largeTitleElement', 'aria-hidden').should.equal('true')
    await bar
      .attributeOf('largeTitleElement', 'data-slot')
      .should.equal('navigation-bar-large-title')
    await bar.styleOf('largeTitleElement', 'font-size').should.equal('34px')
    await bar.styleOf('largeTitleElement', 'line-height').should.equal('41px')
    await bar.styleOf('largeTitleElement', 'font-weight').should.equal('700')
    // one heading
    await bar.read('headingCount').should.equal(1)

    // this browser has scroll timelines
    await the(CSS.supports('animation-timeline: scroll()')).should.be.true()
    await frames()
    // at the top, the large title is the title
    await bar.styleOf('titleElement', 'opacity').should.equal('0')
    // and the bar has no fill and no edge
    await bar.styleOf('element', '--jn-navigation-bar-reveal').should.equal('0')

    const scroller = bar.scroller
    scroller.scrollTop = 200
    await frames()
    // scrolled, the inline title shows
    await bar.styleOf('titleElement', 'opacity').should.equal('1')
    // on its bar
    await bar.styleOf('element', '--jn-navigation-bar-reveal').should.equal('1')
    // the bar stays at the top of the scroller
    await the(Math.abs(box(bar.element).top - box(scroller).top) <= 1).should.be.true()
    await a11yAudit()
  })

  test('a large title over content that does not overflow: the large title is the one title on show', async function () {
    await render(
      <template>
        <div style="height: 300px; overflow: auto">
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Title>Contacts</bar.Title>
          </NavigationBar>
          <NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
          <p>Nobody yet.</p>
        </div>
      </template>,
    )
    const bar = new NavigationBarHarness()
    await frames()
    // nothing scrolls, so the inline title never shows over the large one
    await bar.styleOf('titleElement', 'opacity').should.equal('0')
    await bar.styleOf('element', '--jn-navigation-bar-reveal').should.equal('0')
    await a11yAudit()
  })

  test('it works in a fullscreen app shell, where the content scrolls under it', async function () {
    await render(
      <template>
        <AppShell @fullscreen={{true}} as |shell|>
          <shell.Main>
            <NavigationStack @depth={{1}} as |stack|>
              <NavigationBar @largeTitle={{true}} as |bar|>
                <bar.Leading><stack.BackButton /></bar.Leading>
                <bar.Title>Ada</bar.Title>
              </NavigationBar>
              <NavigationBarLargeTitle>Ada</NavigationBarLargeTitle>
              <div style="height: 3000px">Details</div>
            </NavigationStack>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    const bar = new NavigationBarHarness()
    await bar.textOf('leading').should.equal('Back')
    shell.main.scrollTop = 500
    await frames()
    // the bar sticks
    await the(Math.abs(box(bar.element).top - box(shell.main).top) <= 1).should.be.true()
    await bar.styleOf('titleElement', 'opacity').should.equal('1')
    await a11yAudit()
  })

  test("under a fullscreen app shell's header, the bar stops below the header", async function () {
    await render(
      <template>
        <AppShell @fullscreen={{true}} as |shell|>
          <shell.Header @as="div">Window</shell.Header>
          <shell.Main>
            <NavigationBar as |bar|>
              <bar.Title>Ada</bar.Title>
            </NavigationBar>
            <div style="height: 3000px">Details</div>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness()
    const bar = new NavigationBarHarness()
    // The shell's content has the header's height as its scroll padding, and a sticky element
    // stops at the scroll padding: the bar needs no offset of its own.
    await bar.styleOf('element', 'top').should.equal('0px')
    shell.main.scrollTop = 500
    await frames()
    // scrolled, the bar is under the header, not behind it
    await the(Math.abs(box(bar.element).top - box(shell.header).bottom) <= 1).should.be.true()
    await a11yAudit()
  })

  test('right to left, leading is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <NavigationBar as |bar|>
            <bar.Leading>رجوع</bar.Leading>
            <bar.Title>جهات الاتصال</bar.Title>
            <bar.Trailing>إضافة</bar.Trailing>
          </NavigationBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new NavigationBarHarness()
    // leading on the right
    await the(box(bar.leading!).left >= box(bar.titleElement!).right - 1).should.be.true()
    // trailing on the left
    await the(box(bar.trailing!).right <= box(bar.titleElement!).left + 1).should.be.true()
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it has no string of its own', async function () {
      await render(
        <template>
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Title>⟦title⟧</bar.Title>
          </NavigationBar>
          <NavigationBarLargeTitle>⟦title⟧</NavigationBarLargeTitle>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
