import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array, fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  SplitView,
  splitViewStateFromCookie,
  type SplitViewColumn,
  type SplitViewLayout,
  type SplitViewVisibility,
} from '@ember-joinery/ember'
import { pressKey, pseudoTranslator, setupTranslator, the } from '@ember-joinery/test-support'
import { SplitViewPage } from 'test-app/tests/helpers/harnesses/components/split-view'

const box = (element: Element) => element.getBoundingClientRect()
const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 2

/** Waits for the browser to tell the view its new width. */
const nextFrame = async () => {
  await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
  await settled()
}

const clearCookie = (name: string) => (document.cookie = `${name}=; path=/; max-age=0`)

/** The width an app gives the sidebar in each layout: a rail in the medium one. */
const railWidth = (layout: SplitViewLayout) => (layout === 'medium' ? 192 : 256)

/** Audits the page in the light theme, then in the dark theme: `.dark` on `<html>`, as apps set it. */
const auditLightAndDark = async () => {
  await a11yAudit()
  const html = document.documentElement
  html.classList.add('dark')
  try {
    await a11yAudit()
  } finally {
    html.classList.remove('dark')
  }
}

module('Integration | components | split-view', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders two columns side by side, each a labelled region', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @name="notes" @cookieName={{false}} as |view|>
            <view.Sidebar><a href="#inbox">Inbox</a></view.Sidebar>
            <view.Detail><view.SidebarToggle /><h1>Note</h1></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage('notes')
    await view.tagNameOf('element').should.equal('div')
    await view.attributeOf('element', 'data-jn-split-view').should.not.be.null()
    await view.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await view.attributeOf('element', 'data-visibility').should.equal('all')
    await view.attributeOf('element', 'data-mode').should.equal('tile')
    await view.attributeOf('element', 'data-sidebar').should.equal('tiled')
    await view.attributeOf('element', 'data-compact').should.be.null()
    await view.read('visibility').should.equal('all')
    await view.read('mode').should.equal('tile')
    await view.read('sidebarLayout').should.equal('tiled')
    await view.read('isCompact').should.be.false()
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    await view.read('has', 'sidebar').should.be.true()
    await view.read('has', 'content').should.be.false()

    await view.tagNameOf('sidebar').should.equal('section')
    await view.attributeOf('sidebar', 'aria-label').should.equal('Sidebar')
    await view.tagNameOf('detail').should.equal('section')
    await view.attributeOf('detail', 'aria-label').should.equal('Detail')
    // the default width
    await view.read('widthOf', 'sidebar').should.equal(256)
    // the sidebar is before the detail
    await the(box(view.sidebar).right <= box(view.detail).left).should.be.true()
    // they fill it
    await the(
      Boolean(near(view.widthOf('sidebar') + view.widthOf('detail') + 1, 1000)),
    ).should.be.true()
    await view.styleOf('element', 'position').should.equal('relative')
    await view.styleOf(view.detail.firstElementChild!, 'overflow-y').should.equal('auto')

    const [separator] = view.separators
    await view.attributeOf(separator!, 'role').should.equal('separator')
    await view.attributeOf(separator!, 'aria-orientation').should.equal('vertical')
    await view.attributeOf(separator!, 'aria-label').should.equal('Resize the sidebar')
    await view.attributeOf(separator!, 'aria-controls').should.equal(view.sidebar.id)
    await view.attributeOf(separator!, 'tabindex').should.equal('0')
    await view.styleOf(separator!, 'width').should.equal('1px')

    await view.tagNameOf('sidebarToggle').should.equal('button')
    await view.attributeOf('sidebarToggle', 'aria-expanded').should.equal('true')
    await view.attributeOf('sidebarToggle', 'aria-controls').should.equal(view.sidebar.id)
    await view.textOf('sidebarToggle').should.equal('Toggle Sidebar')
    await view.read('backButton').should.be.null()
    await a11yAudit()
  })

  test('three columns, with widths, labels, tags and materials', async function () {
    await render(
      <template>
        <div style="width: 1200px; height: 300px">
          <SplitView @cookieName={{false}} as |view|>
            <view.Sidebar @label="Mailboxes" @as="nav" @material={{true}} @defaultWidth={{200}}>
              <a href="#inbox">Inbox</a>
            </view.Sidebar>
            <view.Content @label="Messages" @defaultWidth={{300}} @material={{true}}>
              List
            </view.Content>
            <view.Detail @label="Message" @as="main">Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    await view.tagNameOf('sidebar').should.equal('nav')
    await view.attributeOf('sidebar', 'aria-label').should.equal('Mailboxes')
    await view.classesOf('sidebar').should.include('jn-material')
    await view.attributeOf('sidebar', 'data-material').should.equal('sidebar')
    await view.attributeOf('sidebar', 'data-material-blending').should.equal('behind-window')
    await view.attributeOf('content', 'aria-label').should.equal('Messages')
    await view.classesOf('content').should.include('jn-material')
    await view.attributeOf('content', 'data-material-blending').should.be.null()
    await view.tagNameOf('detail').should.equal('main')
    await view.classesOf('detail').should.not.include('jn-material')
    await view.read('widthOf', 'sidebar').should.equal(200)
    await view.read('widthOf', 'content').should.equal(300)
    // the detail takes the rest
    await the(near(view.widthOf('detail'), 1200 - 200 - 300 - 2)).should.be.true()
    await view.read('separators').should.have.length(2)
    await view.attributeOf(view.separators[1]!, 'aria-label').should.equal('Resize the content')
    await a11yAudit()
  })

  test('a column of text only scrolls with the keyboard', async function () {
    await render(
      <template>
        <div style="width: 800px; height: 200px">
          <SplitView @name="text" @cookieName={{false}} as |view|>
            <view.Sidebar @label="Plants"><p>Ferns</p></view.Sidebar>
            <view.Detail @label="Plant">
              {{#each (array 1 2 3 4 5 6 7 8 9 10 11 12) as |n|}}<p>Row {{n}}</p>{{/each}}
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    // each column is in the tab order
    await new SplitViewPage('text').read('scrollerTabIndexes').should.eql(['0', '0'])
    await a11yAudit()
  })

  test('the separators resize the columns with the keyboard, in their limits', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @cookieName={{false}} as |view|>
            <view.Sidebar @minWidth={{200}} @defaultWidth={{250}} @maxWidth={{300}}>
              Links
            </view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.pressSeparator(0, 'ArrowRight')
    // the right arrow makes the sidebar wider
    await the(view.widthOf('sidebar') > 250).should.be.true()
    await view.pressSeparator(0, 'End')
    // End goes to its maximum
    await the(near(view.widthOf('sidebar'), 300)).should.be.true()
    await view.pressSeparator(0, 'Home')
    // Home goes to its minimum
    await the(near(view.widthOf('sidebar'), 200)).should.be.true()
    await a11yAudit()
  })

  test('@resizable={{false}} gives fixed widths and a 1px divider', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @resizable={{false}} @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    const [separator] = view.separators
    await view.attributeOf(separator!, 'aria-disabled').should.equal('true')
    await view.attributeOf(separator!, 'tabindex').should.be.null()
    await view.styleOf(separator!, 'width').should.equal('1px')
    await view.styleOf(separator!, 'cursor').should.not.equal('not-allowed')
    separator!.focus()
    await pressKey('ArrowRight')
    await view.read('widthOf', 'sidebar').should.equal(256)
    await a11yAudit()
  })

  test('uncontrolled visibility: the toggle hides and shows the sidebar', async function () {
    const changes: string[] = []
    const changed = (visibility: SplitViewVisibility) => changes.push(visibility)
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @cookieName={{false}} @onVisibilityChange={{changed}} as |view|>
            <view.Sidebar><button type="button">In the sidebar</button></view.Sidebar>
            <view.Detail>
              <view.SidebarToggle @label="Navigation" />
              <button type="button" data-test-all {{on "click" (fn view.setVisibility "all")}}>
                {{view.visibility}}
              </button>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.textOf('sidebarToggle').should.equal('Navigation')
    view.sidebarButton.focus()
    await view.toggleSidebar()
    // two columns: the toggle leaves the detail
    await view.read('visibility').should.equal('detail-only')
    await view.read('sidebarLayout').should.equal('hidden')
    await view.read('columnNames').should.eql(['detail'])
    await view.read('separators').should.have.length(0)
    // the detail takes the width
    await the(near(view.widthOf('detail'), 1000)).should.be.true()
    await view.attributeOf('sidebarToggle', 'aria-expanded').should.equal('false')
    await view.isFocusedAt('sidebarToggle').should.be.true()

    await view.clickButton('all')
    await view.textOf(view.button('all')).should.equal('all')
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    // the sidebar comes back at its width
    await the(near(view.widthOf('sidebar'), 256)).should.be.true()
    await the(changes).should.eql(['detail-only', 'all'])
    await a11yAudit()
  })

  test('@defaultVisibility, and the toggle of three columns keeps the content', async function () {
    await render(
      <template>
        <div style="width: 1200px; height: 300px">
          <SplitView @defaultVisibility="detail-only" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Content>List</view.Content>
            <view.Detail>
              <view.SidebarToggle />
              <button
                type="button"
                data-test-double
                {{on "click" (fn view.setVisibility "double-column")}}
              >Two</button>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('columnNames').should.eql(['detail'])
    await view.clickButton('double')
    await view.read('columnNames').should.eql(['content', 'detail'])
    // the content has its default width
    await the(near(view.widthOf('content'), 320)).should.be.true()
    await view.toggleSidebar()
    await view.read('visibility').should.equal('all')
    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    await view.toggleSidebar()
    await view.read('visibility').should.equal('double-column')
    await a11yAudit()
  })

  test('controlled visibility stays as the caller passes it', async function () {
    class State {
      @tracked visibility: SplitViewVisibility = 'all'
      asked: string[] = []
      ask = (visibility: SplitViewVisibility) => this.asked.push(visibility)
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView
            @visibility={{state.visibility}}
            @onVisibilityChange={{state.ask}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.SidebarToggle /></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.toggleSidebar()
    await the(state.asked).should.eql(['detail-only'])
    // it does not change itself
    await view.read('visibility').should.equal('all')
    state.visibility = 'detail-only'
    await settled()
    await view.read('columnNames').should.eql(['detail'])
  })

  test('@mode="overlay": a sidebar shown in a tight view slides over the detail', async function () {
    await render(
      <template>
        <div style="width: 500px; height: 300px">
          <SplitView
            @name="tight"
            @mode="overlay"
            @compactBreakpoint={{0}}
            @defaultVisibility="detail-only"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar><a href="#inbox">Inbox</a></view.Sidebar>
            <view.Detail><view.SidebarToggle /><p>Body</p></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage('tight')
    await view.read('mode').should.equal('overlay')
    await view.read('sidebarLayout').should.equal('hidden')
    await view.read('backdrop').should.be.null()

    await view.toggleSidebar()
    // 500px is less than 256px + 320px
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.styleOf('sidebar', 'position').should.equal('absolute')
    await the(near(view.widthOf('sidebar'), 256)).should.be.true()
    // the detail keeps the width
    await the(near(view.widthOf('detail'), 500)).should.be.true()
    // the sidebar is over it
    await the(view.sidebar.offsetLeft).should.equal(view.detail.offsetLeft)
    await view.read('separators').should.have.length(0)
    // a backdrop is behind the sidebar
    await view.locate('backdrop').should.not.be.absent()
    // focus moves into the sidebar
    await view.isFocusedAt('sidebar').should.be.true()
    await a11yAudit()

    await pressKey('Escape')
    // Escape closes it
    await view.read('sidebarLayout').should.equal('hidden')
    // focus returns
    await view.isFocusedAt('sidebarToggle').should.be.true()

    await view.toggleSidebar()
    await view.pressBackdrop()
    // a click on the backdrop closes it
    await view.read('visibility').should.equal('detail-only')
  })

  test('@mode="displace": a sidebar shown in a tight view pushes the detail off the edge', async function () {
    await render(
      <template>
        <div style="width: 500px; height: 300px">
          <SplitView @mode="displace" @compactBreakpoint={{0}} @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail @minWidth={{400}}><view.SidebarToggle />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('sidebarLayout').should.equal('displaced')
    await the(near(view.widthOf('sidebar'), 256)).should.be.true()
    // the detail keeps the width of the view
    await the(near(view.widthOf('detail'), 499)).should.be.true()
    // part of it is off the edge
    await the(box(view.detail).right > box(view.element).right + 100).should.be.true()
    // the view cuts it
    await view.styleOf('element', 'overflow-x').should.not.equal('visible')
    await view.read('backdrop').should.be.null()
    await view.toggleSidebar()
    // the detail comes back
    await the(near(box(view.detail).right, box(view.element).right)).should.be.true()
    await a11yAudit()
  })

  test('a view with room tiles the sidebar in each mode', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @mode="overlay" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    await the(new SplitViewPage().sidebarLayout).should.equal('tiled')
  })

  test('compact: a narrow view shows one column at a time', async function () {
    const shown: string[] = []
    const changed = (column: SplitViewColumn) => shown.push(column)
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @cookieName={{false}} @onCompactColumnChange={{changed}} as |view|>
            <view.Sidebar>
              <view.SidebarToggle />
              <button type="button" data-test-list {{on "click" (fn view.showColumn "content")}}>
                Inbox
              </button>
            </view.Sidebar>
            <view.Content>
              <view.BackButton data-test-content-back />
              <button type="button" data-test-open {{on "click" (fn view.showColumn "detail")}}>
                Message
              </button>
            </view.Content>
            <view.Detail>
              <view.BackButton />
              {{if view.isCompact "narrow" "wide"}}
              <button type="button" data-test-back {{on "click" view.back}}>Up</button>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    // 400px is less than 768px
    await view.read('isCompact').should.be.true()
    await view.attributeOf('element', 'data-compact').should.not.be.null()
    await view.attributeOf('element', 'data-sidebar').should.be.null()
    await view.read('compactColumn').should.equal('sidebar')
    await view.read('columnNames').should.eql(['sidebar'])
    // the column fills the view
    await the(near(view.widthOf('sidebar'), 400)).should.be.true()
    await view.read('separators').should.have.length(0)
    // a narrow view has no sidebar toggle
    await view.read('sidebarToggle').should.be.null()
    // the first column has no back button
    await view.read('backButton').should.be.null()

    await view.clickButton('list')
    await view.read('columnNames').should.eql(['content'])
    await view.tagNameOf('backButton').should.equal('button')
    await view.textOf('backButton').should.equal('Back')
    await view.clickButton('open')
    await view.read('compactColumn').should.equal('detail')
    await view.textOf('detail').should.include('narrow')
    await view.back()
    // back goes to the column before
    await view.read('compactColumn').should.equal('content')
    await view.showColumn('detail')
    await view.clickButton('back')
    await view.read('compactColumn').should.equal('content')
    await view.back()
    await view.read('compactColumn').should.equal('sidebar')
    await the(shown).should.eql(['content', 'detail', 'content', 'detail', 'content', 'sidebar'])
    await a11yAudit()
  })

  test('compact: @defaultCompactColumn, and back skips a column the view does not have', async function () {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @defaultCompactColumn="detail" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.BackButton @label="Mailboxes" />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('columnNames').should.eql(['detail'])
    await view.textOf('backButton').should.equal('Mailboxes')
    await view.back()
    await view.read('compactColumn').should.equal('sidebar')
  })

  test('compact: focus goes to the column that shows when its own column hides', async function () {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @cookieName={{false}} as |view|>
            <view.Sidebar>
              <button type="button" data-test-list {{on "click" (fn view.showColumn "content")}}>
                Inbox
              </button>
            </view.Sidebar>
            <view.Content>
              <button type="button" data-test-open {{on "click" (fn view.showColumn "detail")}}>
                Message
              </button>
            </view.Content>
            <view.Detail><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.clickButton('list')
    // not the body
    await the(document.activeElement).should.equal(view.content)
    // it is not a tab stop
    await view.attributeOf('content', 'tabindex').should.equal('-1')
    // no focus ring
    await view.styleOf('content', 'outline-style').should.equal('none')
    await view.clickButton('open')
    await the(document.activeElement).should.equal(view.detail)
    await view.back()
    // the back button went
    await the(document.activeElement).should.equal(view.content)
    await a11yAudit()
  })

  test('a leading column that the app stops rendering is not a column any more', async function () {
    class State {
      @tracked list = true
    }
    const state = new State()
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView @defaultCompactColumn="detail" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            {{#if state.list}}
              <view.Content>List</view.Content>
            {{/if}}
            <view.Detail><view.BackButton /><view.SidebarToggle />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    state.list = false
    await settled()
    await view.back()
    // back skips the content that went
    await view.read('compactColumn').should.equal('sidebar')
    await view.read('columnNames').should.eql(['sidebar'])

    view.box.style.width = '1000px'
    await nextFrame()
    await view.toggleSidebar()
    // no content column to keep
    await view.read('visibility').should.equal('detail-only')
  })

  test('the harness has no back button when the only one is in a hidden column', async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView @defaultCompactColumn="content" @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Content>List</view.Content>
            <view.Detail><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('backButton').should.be.null()
    await assert.rejects(view.back(), /no back button/)
  })

  test('compact: a controlled @compactColumn, and @compactBreakpoint', async function () {
    class State {
      @tracked column: SplitViewColumn = 'detail'
      show = (column: SplitViewColumn) => (this.column = column)
    }
    const state = new State()
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView
            @compactColumn={{state.column}}
            @onCompactColumnChange={{state.show}}
            @compactBreakpoint={{500}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('isCompact').should.be.true()
    await view.read('compactColumn').should.equal('detail')
    await view.back()
    await the(state.column).should.equal('sidebar')
    await view.read('columnNames').should.eql(['sidebar'])

    view.box.style.width = '600px'
    await nextFrame()
    // 600px is not less than 500px
    await view.read('isCompact').should.be.false()
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
  })

  test('it keeps the visibility and the widths in a cookie', async function () {
    clearCookie('split_view_state')
    clearCookie('mail_split')
    await the(splitViewStateFromCookie()).should.eql({})
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail><view.SidebarToggle /></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    // nothing is kept before a change
    await the(splitViewStateFromCookie()).should.eql({})
    await view.pressSeparator(0, 'End')
    await the(near(splitViewStateFromCookie().sidebar!, 400)).should.be.true()
    await view.toggleSidebar()
    await the(splitViewStateFromCookie().visibility).should.equal('detail-only')
    // the width stays
    await the(near(splitViewStateFromCookie().sidebar!, 400)).should.be.true()
    await view.toggleSidebar()
    // the sidebar comes back at the width it had
    await the(near(view.widthOf('sidebar'), 400)).should.be.true()

    const saved = splitViewStateFromCookie()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <SplitView @defaultVisibility={{saved.visibility}} @cookieName="mail_split" as |view|>
            <view.Sidebar @defaultWidth={{saved.sidebar}}>Links</view.Sidebar>
            <view.Detail><view.SidebarToggle /></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    // a new view starts from what the cookie has
    await the(near(view.widthOf('sidebar'), 400)).should.be.true()
    await view.toggleSidebar()
    await the(splitViewStateFromCookie('mail_split').visibility).should.equal('detail-only')
    // each name is its own cookie
    await the(splitViewStateFromCookie().visibility).should.equal('all')

    document.cookie = 'mail_split=not%20json; path=/'
    // a bad cookie reads as nothing
    await the(splitViewStateFromCookie('mail_split')).should.eql({})
    clearCookie('split_view_state')
    clearCookie('mail_split')
  })

  test('right to left, the sidebar is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1000px; height: 300px">
            <SplitView @cookieName={{false}} as |view|>
              <view.Sidebar>روابط</view.Sidebar>
              <view.Detail><view.SidebarToggle />المحتوى</view.Detail>
            </SplitView>
          </div>
        </DirectionProvider>
      </template>,
    )
    const view = new SplitViewPage()
    // the sidebar is on the right
    await the(box(view.sidebar).left >= box(view.detail).right).should.be.true()
    await view.pressSeparator(0, 'ArrowLeft')
    // the left arrow makes the sidebar wider
    await the(view.widthOf('sidebar') > 256).should.be.true()
    await a11yAudit()
  })

  test('two breakpoints: the compact, the medium and the expanded layout', async function () {
    const layouts: SplitViewLayout[] = []
    const changed = (layout: SplitViewLayout) => layouts.push(layout)
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @defaultCompactColumn="detail"
            @onLayoutChange={{changed}}
            @resizable={{false}}
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar @label="Stack" @defaultWidth={{railWidth view.layout}}>
              <a href="#229">#229</a>
            </view.Sidebar>
            <view.Detail @label="Pull request">
              {{! A scroll region needs an element that takes focus. }}
              <div style="height: 1000px"><a href="#diff">{{view.layout}}</a></div>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    // 400px is less than 600px
    await view.read('layout').should.equal('compact')
    await view.attributeOf('element', 'data-layout').should.equal('compact')
    await view.attributeOf('element', 'data-compact').should.not.be.null()
    await view.read('isCompact').should.be.true()
    await view.read('columnNames').should.eql(['detail'])
    // the view yields its layout
    await view.textOf('detail').should.include('compact')
    const detail = view.detail
    const scroller = detail.firstElementChild as HTMLElement
    const link = view.detailLink
    link.focus()
    scroller.scrollTop = 200

    view.box.style.width = '800px'
    await nextFrame()
    // 800px is from 600px and less than 1024px
    await view.read('layout').should.equal('medium')
    await view.attributeOf('element', 'data-layout').should.equal('medium')
    await view.attributeOf('element', 'data-compact').should.be.null()
    await view.read('isCompact').should.be.false()
    // two panes
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    // @mode="tile" tiles the sidebar
    await view.read('sidebarLayout').should.equal('tiled')
    // the width the app gives the medium layout
    await view.read('widthOf', 'sidebar').should.equal(192)
    // the detail stays in the page
    await view.read('detail').should.equal(detail)
    // and keeps its place
    await the(scroller.scrollTop).should.equal(200)
    // and its focus
    await view.isFocusedAt(link).should.be.true()
    await a11yAudit()

    view.box.style.width = '1200px'
    await nextFrame()
    // 1200px is from 1024px
    await view.read('layout').should.equal('expanded')
    await view.attributeOf('element', 'data-layout').should.equal('expanded')
    // the width the app gives the expanded layout
    await view.read('widthOf', 'sidebar').should.equal(256)
    await view.read('detail').should.equal(detail)
    await the(scroller.scrollTop).should.equal(200)

    view.box.style.width = '400px'
    await nextFrame()
    // a fold back keeps the detail too
    await view.read('detail').should.equal(detail)
    await the(scroller.scrollTop).should.equal(200)
    await view.isFocusedAt(link).should.be.true()
    await the(layouts).should.eql(['compact', 'medium', 'expanded', 'compact'])
    await auditLightAndDark()
  })

  test('without @expandedBreakpoint, a view has no medium layout', async function () {
    await render(
      <template>
        <div data-test-box style="width: 700px; height: 300px">
          <SplitView @compactBreakpoint={{600}} @cookieName={{false}} as |view|>
            <view.Sidebar>Links</view.Sidebar>
            <view.Detail>Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    // from 600px, as one breakpoint gives
    await view.read('layout').should.equal('expanded')
    // the default compact mode
    await view.read('compactMode').should.equal('stack')
    view.box.style.width = '500px'
    await nextFrame()
    await view.read('layout').should.equal('compact')
    // the stack starts at the sidebar
    await view.read('compactColumn').should.equal('sidebar')
    await a11yAudit()
  })

  test('medium: @mode="overlay" shows the sidebar over the detail, though the columns fit', async function () {
    await render(
      <template>
        <div data-test-box style="width: 900px; height: 300px">
          <SplitView
            @mode="overlay"
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @defaultVisibility="detail-only"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar @label="Stack">
              {{! An app styles its links: the browser's blue is too dark on the dark sidebar. }}
              <a href="#229" style="color: inherit">#229</a>
            </view.Sidebar>
            <view.Detail @label="Files"><view.SidebarToggle /><p>Diff</p></view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('layout').should.equal('medium')
    await view.read('sidebarLayout').should.equal('hidden')

    await view.toggleSidebar()
    // 900px is more than 256px + 320px
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.attributeOf('sidebar', 'data-floating').should.not.be.null()
    // focus moves into it
    await view.isFocusedAt('sidebar').should.be.true()
    // a backdrop is behind the sidebar
    await view.locate('backdrop').should.not.be.absent()
    // the detail keeps the width
    await the(near(view.widthOf('detail'), 900)).should.be.true()
    await auditLightAndDark()

    await pressKey('Escape')
    // Escape closes it
    await view.read('sidebarLayout').should.equal('hidden')
    // focus returns
    await view.isFocusedAt('sidebarToggle').should.be.true()

    view.box.style.width = '1200px'
    await nextFrame()
    await view.toggleSidebar()
    await view.read('layout').should.equal('expanded')
    // the expanded layout has room for it
    await view.read('sidebarLayout').should.equal('tiled')
    await view.read('backdrop').should.be.null()
  })

  test('@compactMode="overlay": a compact view shows the detail, and the sidebar over it', async function () {
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <SplitView @compactMode="overlay" @cookieName={{false}} as |view|>
            <view.Sidebar @label="Stack">
              <button type="button" data-test-pick {{on "click" (fn view.showColumn "detail")}}>
                #229
              </button>
            </view.Sidebar>
            <view.Detail @label="Pull request">
              <view.BackButton />
              <view.SidebarToggle @label="Stack #12, 2 of 4" />
              <p>#226</p>
            </view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('isCompact').should.be.true()
    await view.read('compactMode').should.equal('overlay')
    await view.attributeOf('element', 'data-compact-mode').should.equal('overlay')
    // the sidebar is not a column of the stack
    await view.read('compactColumn').should.equal('detail')
    await view.read('columnNames').should.eql(['detail'])
    await view.read('sidebarLayout').should.equal('hidden')
    // the detail is the first column
    await view.read('backButton').should.be.null()
    await view.tagNameOf('sidebarToggle').should.equal('button')
    await view.attributeOf('sidebarToggle', 'aria-expanded').should.equal('false')
    await view.textOf('sidebarToggle').should.equal('Stack #12, 2 of 4')

    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('overlaid')
    // the sidebar is over the detail
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    await view.attributeOf('sidebar', 'data-floating').should.not.be.null()
    // focus moves into it
    await view.isFocusedAt('sidebar').should.be.true()
    await view.styleOf('sidebar', 'position').should.equal('absolute')
    // the detail keeps the width
    await the(near(view.widthOf('detail'), 400)).should.be.true()
    await view.attributeOf('sidebarToggle', 'aria-expanded').should.equal('true')
    await view.attributeOf('sidebarToggle', 'aria-controls').should.equal(view.sidebar.id)
    // a backdrop is behind the sidebar
    await view.locate('backdrop').should.not.be.absent()
    await auditLightAndDark()

    await pressKey('Escape')
    // Escape closes it
    await view.read('sidebarLayout').should.equal('hidden')
    // focus returns to the toggle
    await view.isFocusedAt('sidebarToggle').should.be.true()

    await view.toggleSidebar()
    await view.clickButton('pick')
    // showColumn() closes it
    await view.read('sidebarLayout').should.equal('hidden')
    await view.read('compactColumn').should.equal('detail')
    // focus does not go to the body
    await view.isFocusedAt('sidebarToggle').should.be.true()

    await view.toggleSidebar()
    await view.pressBackdrop()
    // a click on the backdrop closes it
    await view.read('sidebarLayout').should.equal('hidden')

    view.box.style.width = '1000px'
    await nextFrame()
    await view.read('isCompact').should.be.false()
    // a wide view keeps its own visibility
    await view.read('sidebarLayout').should.equal('tiled')
    await view.attributeOf('sidebarToggle', 'aria-expanded').should.equal('true')
  })

  test('@compactMode="overlay" with three columns: the stack is the content and the detail', async function () {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <SplitView
            @compactMode="overlay"
            @defaultCompactColumn="content"
            @cookieName={{false}}
            as |view|
          >
            <view.Sidebar @label="Mailboxes">Inbox</view.Sidebar>
            <view.Content @label="Messages">
              <view.BackButton />
              <view.SidebarToggle />
              <button type="button" data-test-open {{on "click" (fn view.showColumn "detail")}}>
                Message
              </button>
            </view.Content>
            <view.Detail @label="Message"><view.BackButton />Body</view.Detail>
          </SplitView>
        </div>
      </template>,
    )
    const view = new SplitViewPage()
    await view.read('columnNames').should.eql(['content'])
    // the content is the first column
    await view.read('backButton').should.be.null()
    await view.clickButton('open')
    await view.read('columnNames').should.eql(['detail'])
    await view.back()
    // back goes to the content
    await view.read('compactColumn').should.equal('content')
    await view.toggleSidebar()
    await view.read('columnNames').should.eql(['sidebar', 'content'])
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      await render(
        <template>
          <div style="width: 1200px; height: 300px">
            <SplitView @cookieName={{false}} as |view|>
              <view.Sidebar>⟦nav⟧</view.Sidebar>
              <view.Content>⟦list⟧</view.Content>
              <view.Detail><view.SidebarToggle />⟦detail⟧</view.Detail>
            </SplitView>
          </div>
          <div style="width: 400px; height: 300px">
            <SplitView @defaultCompactColumn="detail" @cookieName={{false}} as |view|>
              <view.Sidebar>⟦nav⟧</view.Sidebar>
              <view.Detail><view.BackButton />⟦detail⟧</view.Detail>
            </SplitView>
          </div>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
