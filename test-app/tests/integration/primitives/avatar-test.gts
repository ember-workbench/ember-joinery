import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getSettledState, render, rerender, settled, waitUntil } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Avatar, ImageLoader, type ImageLoadingStatus } from '@ember-joinery/primitives/avatar'
import { AvatarHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own status text with `data-test-status`, the nth in the document. */
const status = (index = 0) => new FixtureHarness('status', index)

// A 1×1 grey PNG, so an image loads without the network.
const IMAGE =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=='
// Not an image: it fails at once, without the network.
const BROKEN = 'data:image/png;base64,AAAA'

/**
 * A stand-in for the browser's `Image`, so a test decides when an image loads or fails: the
 * loader never hears from it until the test calls `load()` or `fail()`.
 */
class PendingImage extends EventTarget {
  static made: PendingImage[] = []
  src = ''
  complete = false
  naturalWidth = 0
  crossOrigin: string | null = null
  referrerPolicy = ''
  constructor() {
    super()
    PendingImage.made.push(this)
  }
  load(): void {
    this.complete = true
    this.naturalWidth = 1
    this.dispatchEvent(new Event('load'))
  }
  fail(): void {
    this.complete = true
    this.dispatchEvent(new Event('error'))
  }
}

module('Integration | primitives | avatar', function (hooks) {
  setupRenderingTest(hooks)

  let RealImage: typeof Image
  hooks.beforeEach(function () {
    RealImage = window.Image
    PendingImage.made = []
  })
  hooks.afterEach(function () {
    window.Image = RealImage
  })
  /** Swaps in `PendingImage` for the rest of the test. */
  const holdImages = () => {
    window.Image = PendingImage as unknown as typeof Image
  }

  test("the image renders once it has loaded, and the fallback doesn't", async function () {
    await render(
      <template>
        <Avatar @name="loaded" as |a|>
          <a.Image @src={{IMAGE}} alt="Ada" />
          <a.Fallback>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    const avatar = new AvatarHarness('loaded')
    await avatar.tagNameOf('element').should.equal('span')
    await avatar.attributeOf('element', 'data-loading').should.be.null()
    await avatar.attributeOf('element', 'data-error').should.be.null()
    await avatar.tagNameOf('image').should.equal('img')
    await avatar.attributeOf('image', 'src').should.equal(IMAGE)
    await avatar.attributeOf('image', 'alt').should.equal('Ada')
    // no fallback once the image shows
    await avatar.read('fallback').should.be.null()
    await avatar.read('status').should.equal('loaded')
    await avatar.read('label').should.equal('Ada')
    // the headless avatar has no size
    await avatar.read('size').should.be.null()
    await a11yAudit()
  })

  test('a broken image leaves the fallback, and marks the avatar data-error', async function () {
    await render(
      <template>
        <Avatar @name="broken" as |a|>
          <a.Image @src={{BROKEN}} alt="Ada" />
          <a.Fallback>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    const avatar = new AvatarHarness('broken')
    await avatar.read('image').should.be.null()
    await avatar.tagNameOf('fallback').should.equal('span')
    await avatar.textOf('fallback').should.equal('AL')
    await avatar.attributeOf('element', 'data-error').should.not.be.null()
    await avatar.read('isError').should.be.true()
    // the fallback names it
    await avatar.read('label').should.equal('AL')
    await a11yAudit()
  })

  test("ember-primitives' way: @src on the avatar, and its state yielded", async function () {
    await render(
      <template>
        <Avatar @src={{IMAGE}} @name="root" as |a|>
          <a.Image alt="Ada" />
          <a.Fallback>AL</a.Fallback>
          <span data-test-status>{{a.status}} {{if a.isLoaded "loaded"}}</span>
        </Avatar>
        <Avatar @src={{BROKEN}} @name="root-broken" as |a|>
          <a.Image alt="Ada" />
          <a.Fallback>AL</a.Fallback>
          <span data-test-status>{{a.status}} {{if a.isError "error"}}</span>
        </Avatar>
      </template>,
    )
    const loaded = new AvatarHarness('root')
    await loaded.attributeOf('image', 'src').should.equal(IMAGE)
    await status(0).textOf().should.equal('loaded loaded')

    const broken = new AvatarHarness('root-broken')
    await broken.read('image').should.be.null()
    await broken.read('fallbackText').should.equal('AL')
    await status(1).textOf().should.equal('error error')
    await a11yAudit()
  })

  test('while the image loads, the fallback shows and the avatar is data-loading', async function () {
    holdImages()
    const statuses: ImageLoadingStatus[] = []
    const record = (status: ImageLoadingStatus) => statuses.push(status)
    const rendered = render(
      <template>
        <Avatar @name="pending" as |a|>
          <a.Image
            @src={{IMAGE}}
            @crossOrigin="anonymous"
            @referrerPolicy="no-referrer"
            @onLoadingStatusChange={{record}}
            alt="Ada"
          />
          <a.Fallback>AL</a.Fallback>
          <span data-test-status>{{a.status}}</span>
        </Avatar>
      </template>,
    )
    await waitUntil(() => statuses.length > 0)
    const avatar = new AvatarHarness('pending')
    await avatar.read('isLoading').should.be.true()
    await avatar.attributeOf('element', 'data-loading').should.not.be.null()
    // the fallback shows while it loads
    await avatar.read('fallbackText').should.equal('AL')
    // no <img> until it has loaded
    await avatar.read('image').should.be.null()
    await status().textOf().should.equal('loading')
    // tests wait for the image
    await the(getSettledState().hasPendingWaiters).should.be.true()

    const [image] = PendingImage.made
    // one image loads
    await the(PendingImage.made).should.have.length(1)
    await the(image!.src).should.equal(IMAGE)
    // fetched as the <img> will be
    await the(image!.crossOrigin).should.equal('anonymous')
    await the(image!.referrerPolicy).should.equal('no-referrer')

    image!.load()
    await rendered
    await avatar.read('isLoaded').should.be.true()
    await avatar.attributeOf('element', 'data-loading').should.be.null()
    await avatar.attributeOf('image', 'crossorigin').should.equal('anonymous')
    await avatar.attributeOf('image', 'referrerpolicy').should.equal('no-referrer')
    await avatar.read('fallback').should.be.null()
    // @onLoadingStatusChange heard each
    await the(statuses).should.eql(['loading', 'loaded'])
    await a11yAudit()
  })

  test('a new @src loads the new image, and a failure brings the fallback back', async function () {
    class State {
      @tracked src = IMAGE
    }
    const state = new State()
    await render(
      <template>
        <Avatar @name="change" as |a|>
          <a.Image @src={{state.src}} alt="Ada" />
          <a.Fallback>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    const avatar = new AvatarHarness('change')
    await avatar.read('isLoaded').should.be.true()

    state.src = BROKEN
    await settled()
    await avatar.read('isError').should.be.true()
    await avatar.read('fallbackText').should.equal('AL')

    state.src = `${IMAGE}#again`
    await settled()
    await avatar.read('isLoaded').should.be.true()
    await avatar.read('src').should.equal(`${IMAGE}#again`)
    await a11yAudit()
  })

  test('@delayMs holds the fallback back, so a fast connection never sees it', async function () {
    holdImages()
    const rendered = render(
      <template>
        <Avatar @name="delayed" as |a|>
          <a.Image @src={{IMAGE}} alt="Ada" />
          <a.Fallback @delayMs={{100}}>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    await waitUntil(() => PendingImage.made.length === 1)
    const avatar = new AvatarHarness('delayed')
    await avatar.read('isLoading').should.be.true()
    // not yet
    await avatar.read('fallback').should.be.null()

    await waitUntil(() => avatar.fallback !== null, { timeout: 2000 })
    // after the delay, while it still loads
    await avatar.read('fallbackText').should.equal('AL')

    PendingImage.made[0]!.fail()
    await rendered
    await avatar.read('isError').should.be.true()
    await avatar.read('fallbackText').should.equal('AL')
    await a11yAudit()
  })

  test('a new @delayMs starts the wait over, as in Radix, and none ends it', async function () {
    class State {
      @tracked delay: number | undefined = 60_000
    }
    const state = new State()
    holdImages()
    const rendered = render(
      <template>
        <Avatar @name="redelayed" as |a|>
          <a.Image @src={{IMAGE}} alt="Ada" />
          <a.Fallback @delayMs={{state.delay}}>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    await waitUntil(() => PendingImage.made.length === 1)
    const avatar = new AvatarHarness('redelayed')
    // waiting out a minute
    await avatar.read('fallback').should.be.null()

    state.delay = 50
    await waitUntil(() => avatar.fallback !== null, { timeout: 2000 })
    // after the new, shorter wait
    await avatar.read('fallbackText').should.equal('AL')

    state.delay = 60_000
    await rerender() // not settled(): that would wait for the image, which the test holds
    // once it has shown, a new delay changes nothing
    await avatar.read('fallbackText').should.equal('AL')

    PendingImage.made[0]!.fail()
    await rendered
    await avatar.read('isError').should.be.true()
    await a11yAudit()
  })

  test('taking @delayMs away while it waits shows the fallback at once', async function () {
    class State {
      @tracked delay: number | undefined = 60_000
    }
    const state = new State()
    holdImages()
    const rendered = render(
      <template>
        <Avatar @name="undelayed" as |a|>
          <a.Image @src={{IMAGE}} alt="Ada" />
          <a.Fallback @delayMs={{state.delay}}>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    await waitUntil(() => PendingImage.made.length === 1)
    const avatar = new AvatarHarness('undelayed')
    await avatar.read('fallback').should.be.null()

    state.delay = undefined
    await waitUntil(() => avatar.fallback !== null, { timeout: 2000 })
    // at once, without waiting out the minute
    await avatar.read('fallbackText').should.equal('AL')

    PendingImage.made[0]!.fail()
    await rendered
    await avatar.read('fallbackText').should.equal('AL')
    await a11yAudit()
  })

  test("with a @src on both, only the image's loads: the avatar's would show nowhere", async function () {
    holdImages()
    const rendered = render(
      <template>
        <Avatar @src="https://example.test/avatar.png" @name="both" as |a|>
          <a.Image @src={{IMAGE}} alt="Ada" />
          <a.Fallback>AL</a.Fallback>
        </Avatar>
      </template>,
    )
    const avatar = new AvatarHarness('both')
    await waitUntil(() => PendingImage.made.length > 0 && avatar.isLoading)

    PendingImage.made[0]!.load()
    await rendered
    await avatar.read('isLoaded').should.be.true()
    await avatar.read('src').should.equal(IMAGE)
    // one request, for the image it shows
    await the(PendingImage.made.map(image => image.src)).should.eql([IMAGE])
    await a11yAudit()
  })

  test('without an image, the avatar is idle and shows its fallback', async function () {
    await render(
      <template>
        <Avatar @name="idle" @as="div" as |a|>
          <a.Fallback @as="div">AL</a.Fallback>
          <span data-test-status>{{a.status}}</span>
        </Avatar>
      </template>,
    )
    const avatar = new AvatarHarness('idle')
    await avatar.tagNameOf('element').should.equal('div')
    await avatar.tagNameOf('fallback').should.equal('div')
    await avatar.read('status').should.equal('idle')
    await status().textOf().should.equal('idle')
    await a11yAudit()
  })

  test('ImageLoader: a loaded, a broken and a missing image, and destroy', async function () {
    const loaded = new ImageLoader(IMAGE)
    const broken = new ImageLoader(BROKEN)
    const missing = new ImageLoader(undefined)
    // no src is an error, as in Radix
    await the(missing.status).should.equal('error')
    await settled()
    await the(loaded.status).should.equal('loaded')
    await the(broken.status).should.equal('error')

    holdImages()
    const pending = new ImageLoader(IMAGE)
    const heard: ImageLoadingStatus[] = []
    pending.subscribe(status => heard.push(status))
    await the(pending.status).should.equal('loading')
    await the(getSettledState().hasPendingWaiters).should.be.true()
    pending.destroy()
    // destroying it stops the wait
    await the(getSettledState().hasPendingWaiters).should.be.false()
    PendingImage.made[0]!.load()
    // a destroyed loader hears nothing
    await the(pending.status).should.equal('loading')
    await the(heard).should.eql([])
    for (const loader of [loaded, broken, missing]) loader.destroy()
  })
})
