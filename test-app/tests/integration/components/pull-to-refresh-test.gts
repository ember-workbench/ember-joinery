import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, PullToRefresh } from '@ember-joinery/ember'
import {
  ButtonHarness,
  SpinnerHarness,
  pseudoTranslator,
  sendPointer,
  setupTranslator,
  the,
} from '@ember-joinery/test-support'
import { Feed } from 'test-app/tests/helpers/harnesses/components/pull-to-refresh'

/** A refresh that the test ends. */
class Refresh {
  calls = 0
  #settle: Array<{ resolve: () => void; reject: (error: Error) => void }> = []

  run = (): Promise<void> => {
    this.calls++
    return new Promise<void>((resolve, reject) => this.#settle.push({ resolve, reject }))
  }

  async finish(): Promise<void> {
    this.#settle.shift()!.resolve()
    await settled()
  }

  async fail(): Promise<void> {
    this.#settle.shift()!.reject(new Error('offline'))
    await settled()
  }
}

module('Integration | components | pull-to-refresh', function (hooks) {
  setupRenderingTest(hooks)

  test('it wraps scrolling content, with an indicator and a live region', async function () {
    await render(
      <template>
        <PullToRefresh @name="feed" style="height: 200px">
          <ul><li>One</li><li>Two</li></ul>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed('feed')
    await feed.tagNameOf('element').should.equal('div')
    await feed.attributeOf('element', 'data-jn-pull-to-refresh').should.not.be.null()
    await feed.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await feed.attributeOf('element', 'data-state').should.equal('idle')
    await feed.attributeOf('element', 'data-scroll').should.equal('root')
    await feed.attributeOf('element', 'data-slot').should.be.null()
    await feed.read('state').should.equal('idle')
    await feed.read('isRefreshing').should.be.false()
    await feed.read('announcement').should.equal('')
    // the root scrolls
    await feed.styleOf('element', 'overflow-y').should.equal('auto')
    await feed.styleOf('element', 'overscroll-behavior-y').should.equal('contain')
    await feed.styleOf('element', '--jn-pull-distance').should.equal('0px')

    await feed.attributeOf('indicator', 'aria-hidden').should.equal('true')
    await feed.styleOf('indicator', 'position').should.equal('sticky')
    // hidden while idle
    await feed.styleOf('indicator', 'visibility').should.equal('hidden')
    await feed.attributeOf('status', 'role').should.equal('status')
    await feed.attributeOf('status', 'aria-live').should.equal('polite')
    // visually hidden
    await feed.styleOf('status', 'position').should.equal('absolute')
    // the content is inside
    await feed.locate('list').should.not.be.absent()
    await a11yAudit()
  })

  test('a touch that pulls past the threshold refreshes, until the promise settles', async function () {
    const refresh = new Refresh()
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 200px" as |pull|>
          {{! A control in the content lets the keyboard reach the scroll container. }}
          <Button {{on "click" pull.refresh}}>Refresh</Button>
          <div style="height: 600px">Feed</div>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()

    await feed.pull(60)
    // 60px of finger is 30px of pull: under the threshold
    await the(refresh.calls).should.equal(0)
    await feed.read('state').should.equal('idle')

    await feed.pull(200)
    await the(refresh.calls).should.equal(1)
    await feed.read('state').should.equal('refreshing')
    await feed.read('isRefreshing').should.be.true()
    await feed.read('announcement').should.equal('Refreshing')
    // it rests at the threshold
    await feed.styleOf('element', '--jn-pull-distance').should.equal('64px')
    await feed.styleOf('indicator', 'visibility').should.equal('visible')
    await new SpinnerHarness({ within: feed.indicator }).tagNameOf().should.equal('svg')

    await feed.pull(200)
    // not again while it refreshes
    await the(refresh.calls).should.equal(1)

    await refresh.finish()
    await feed.read('state').should.equal('idle')
    await feed.read('isRefreshing').should.be.false()
    await feed.read('announcement').should.equal('Updated')
    await feed.styleOf('element', '--jn-pull-distance').should.equal('0px')
    await a11yAudit()
  })

  test('the states of a pull: pulling, armed, and back', async function () {
    let calls = 0
    const refresh = () => void calls++
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh}} @threshold={{40}} style="height: 200px">
          <:indicator as |pull|>
            <span id="mine">{{pull.state}} {{pull.progress}}</span>
          </:indicator>
          <:default><div id="content" style="height: 600px">Feed</div></:default>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    const content = feed.content
    const at = (y: number) => ({ clientX: 10, clientY: y, pointerType: 'touch' })

    await sendPointer(content, 'pointerdown', at(100))
    await sendPointer(content, 'pointermove', at(140))
    await feed.read('state').should.equal('pulling')
    // half the finger
    await feed.styleOf('element', '--jn-pull-distance').should.equal('20px')
    // the indicator block gets the state and progress
    await feed.textOf('ownIndicator').should.equal('pulling 0.5')
    await sendPointer(content, 'pointermove', at(200))
    await feed.read('state').should.equal('armed')
    await feed.textOf('ownIndicator').should.equal('armed 1')
    await sendPointer(content, 'pointermove', at(120))
    // back under the threshold
    await feed.read('state').should.equal('pulling')
    await sendPointer(content, 'pointermove', at(90))
    // above where it started
    await feed.read('state').should.equal('idle')
    await sendPointer(content, 'pointermove', at(200))
    await sendPointer(content, 'pointercancel', at(200))
    // a cancelled touch does not refresh
    await feed.read('state').should.equal('idle')
    await the(calls).should.equal(0)

    await sendPointer(content, 'pointerdown', at(100))
    await sendPointer(content, 'pointermove', at(200))
    await sendPointer(content, 'pointerup', { ...at(200), buttons: 0 })
    // a refresh that returns nothing
    await the(calls).should.equal(1)
    // ends at once
    await feed.read('state').should.equal('idle')
    await feed.read('announcement').should.equal('Updated')
  })

  test('it does nothing for a mouse, away from the top, or when disabled', async function () {
    class State {
      @tracked disabled = false
    }
    const state = new State()
    let calls = 0
    const refresh = () => void calls++
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh}} @disabled={{state.disabled}} style="height: 200px">
          <div style="height: 600px">Feed</div>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    await feed.pull(300, { pointerType: 'mouse' })
    // a mouse does not pull
    await the(calls).should.equal(0)
    await feed.pull(300, { pointerType: 'pen' })
    // a pen does
    await the(calls).should.equal(1)

    feed.element.scrollTop = 50
    await feed.pull(300)
    // not while it is scrolled
    await the(calls).should.equal(1)
    feed.element.scrollTop = 0

    state.disabled = true
    await settled()
    await feed.attributeOf('element', 'data-disabled').should.not.be.null()
    await feed.refresh()
    // disabled
    await the(calls).should.equal(1)
  })

  test('it yields refresh and isRefreshing, for a button', async function () {
    const refresh = new Refresh()
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 200px" as |pull|>
          <Button @name="refresh" disabled={{pull.isRefreshing}} {{on "click" pull.refresh}}>
            Refresh
          </Button>
          <output>{{pull.state}}</output>
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    const button = new ButtonHarness('refresh')
    await button.click()
    await the(refresh.calls).should.equal(1)
    await feed.read('isRefreshing').should.be.true()
    await button.read('isDisabled').should.be.true()
    await feed.textOf('output').should.equal('refreshing')
    await feed.read('announcement').should.equal('Refreshing')
    await refresh.finish()
    await button.read('isDisabled').should.be.false()
    await feed.read('announcement').should.equal('Updated')
    await a11yAudit()
  })

  test('a refresh that fails ends the state, and does not say Updated', async function () {
    const refresh = new Refresh()
    let start!: () => Promise<void>
    const grab = (action: () => Promise<void>) => void (start = action)
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px" as |pull|>
          {{grab pull.refresh}}
          Feed
        </PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    const failure = start().catch((error: Error) => error.message)
    await settled()
    await feed.read('isRefreshing').should.be.true()
    await refresh.fail()
    // the failure is the caller’s to handle
    await the(await failure).should.equal('offline')
    await feed.read('state').should.equal('idle')
    // it did not update
    await feed.read('announcement').should.equal('')
  })

  test('a refresh that fails after a pull is not an unhandled rejection', async function () {
    const refresh = new Refresh()
    const unhandled: unknown[] = []
    const record = (event: PromiseRejectionEvent) => {
      event.preventDefault()
      unhandled.push(event.reason)
    }
    window.addEventListener('unhandledrejection', record)
    await render(
      <template>
        <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px">Feed</PullToRefresh>
      </template>,
    )
    const feed = new Feed()
    await feed.pull(300)
    await feed.read('isRefreshing').should.be.true()
    await refresh.fail()
    // The browser reports an unhandled rejection in a task of its own.
    await new Promise(resolve => setTimeout(resolve, 50))
    window.removeEventListener('unhandledrejection', record)
    // the gesture has no caller, so the component takes it
    await the(unhandled).should.eql([])
    await feed.read('state').should.equal('idle')
    // it did not update
    await feed.read('announcement').should.equal('')
  })

  test('@scroll="window" and @scrollElement pull at the top of another scroll container', async function () {
    class State {
      @tracked scroller: HTMLElement | undefined
    }
    const state = new State()
    let calls = 0
    const refresh = () => void calls++
    await render(
      <template>
        <div id="outer" style="height: 200px; overflow-y: auto">
          <PullToRefresh @name="element" @onRefresh={{refresh}} @scrollElement={{state.scroller}}>
            <div style="height: 600px">Feed</div>
          </PullToRefresh>
        </div>
        <PullToRefresh @name="window" @onRefresh={{refresh}} @scroll="window">Short</PullToRefresh>
      </template>,
    )
    const feed = new Feed('element')
    const outer = feed.outer
    state.scroller = outer
    await settled()
    await feed.attributeOf('element', 'data-scroll').should.equal('element')
    // the root does not scroll
    await feed.styleOf('element', 'overflow-y').should.equal('visible')
    outer.scrollTop = 80
    await feed.pull(300)
    // the other container is scrolled
    await the(calls).should.equal(0)
    outer.scrollTop = 0
    await feed.pull(300)
    await the(calls).should.equal(1)
    // it contains its overscroll
    await the(outer.style.overscrollBehaviorY).should.equal('contain')

    const page = new Feed('window')
    await page.attributeOf('element', 'data-scroll').should.equal('window')
    await page.styleOf('element', 'overflow-y').should.equal('visible')
    await the(document.documentElement.style.overscrollBehaviorY).should.equal('contain')
    await page.refresh()
    await the(calls).should.equal(2)
  })

  test('the window gets its overscroll back when the component goes', async function () {
    class State {
      @tracked shown = true
    }
    const state = new State()
    await render(
      <template>
        {{#if state.shown}}<PullToRefresh @scroll="window">Short</PullToRefresh>{{/if}}
      </template>,
    )
    await the(document.documentElement.style.overscrollBehaviorY).should.equal('contain')
    state.shown = false
    await settled()
    await the(document.documentElement.style.overscrollBehaviorY).should.equal('')
  })

  test('it can go while a refresh is in progress', async function () {
    class State {
      @tracked shown = true
    }
    const state = new State()
    const refresh = new Refresh()
    await render(
      <template>
        {{#if state.shown}}
          <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px">Feed</PullToRefresh>
        {{/if}}
      </template>,
    )
    await new Feed().refresh()
    state.shown = false
    await settled()
    await refresh.finish()
    // and nothing fails
    await new Feed().read('exists').should.be.false()
  })

  test('right to left, the indicator stays in the middle', async function () {
    const refresh = new Refresh()
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <PullToRefresh @onRefresh={{refresh.run}} style="height: 200px" as |pull|>
            <Button {{on "click" pull.refresh}}>تحديث</Button>
            <div style="height: 600px">المحتوى</div>
          </PullToRefresh>
        </DirectionProvider>
      </template>,
    )
    const feed = new Feed()
    await feed.refresh()
    const root = await feed.boxOf('element')
    const indicator = await feed.boxOf('indicator')
    // centred (but for the scroll bar)
    await the(
      Math.abs(indicator.left - root.left - (root.right - indicator.right)),
    ).should.not.be.above(16)
    await refresh.finish()
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      const refresh = new Refresh()
      await render(
        <template>
          <PullToRefresh @onRefresh={{refresh.run}} style="height: 100px">⟦feed⟧</PullToRefresh>
        </template>,
      )
      const feed = new Feed()
      await feed.refresh()
      await feed.read('announcement').should.not.equal('')
      await the(unlocalized()).should.eql([])
      await refresh.finish()
      await feed.read('announcement').should.not.equal('')
      await the(unlocalized()).should.eql([])
    })

    test('@refreshingLabel and @updatedLabel word the announcements', async function () {
      const refresh = new Refresh()
      await render(
        <template>
          <PullToRefresh
            @onRefresh={{refresh.run}}
            @refreshingLabel="Loading mail"
            @updatedLabel="Mail is current"
            style="height: 100px"
          >⟦feed⟧</PullToRefresh>
        </template>,
      )
      const feed = new Feed()
      await feed.refresh()
      await feed.read('announcement').should.equal('Loading mail')
      await refresh.finish()
      await feed.read('announcement').should.equal('Mail is current')
    })
  })
})
