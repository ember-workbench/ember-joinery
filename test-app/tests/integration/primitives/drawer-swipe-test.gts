import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { Drawer } from '@ember-joinery/primitives/drawer'
import { DrawerHarness } from '@ember-joinery/test-support'

// The drawer reads a flick from the wall clock (Date.now). On a slow CI machine each timer fires
// late, so a swipe that waits between its pointer events can be too slow to count as a flick.

// A bottom drawer 300px high: a 40px drag is too short to close it, so only a flick closes it.
const Panel = <template>
  <style>
    .swipe-panel {
      position: fixed;
      inset: auto 0 0 0;
      height: 300px;
      margin: 0;
      padding: 0;
      border: 0;
      background: white;
      color: black;
    }
  </style>
</template>

module('Integration | primitives | drawer | swipe on a slow machine', function (hooks) {
  setupRenderingTest(hooks)

  test('DrawerHarness.swipe() is a flick also when each timer fires 100ms late', async function (assert) {
    await render(
      <template>
        <Panel />
        <Drawer as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="swipe-panel"><d.Title>Flick me</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    drawer.finishAnimations()

    const realSetTimeout = window.setTimeout
    const late = ((
      handler: Parameters<typeof window.setTimeout>[0],
      ms?: number,
      ...rest: unknown[]
    ) => realSetTimeout(handler, (ms ?? 0) + 100, ...rest)) as typeof window.setTimeout
    window.setTimeout = late
    try {
      await drawer.swipe(40)
    } finally {
      window.setTimeout = realSetTimeout
    }
    assert.false(drawer.isOpen, 'a flick closes it')
  })

  test('a 40px drag at a slow pace does not close it', async function (assert) {
    await render(
      <template>
        <Panel />
        <Drawer as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="swipe-panel"><d.Title>Drag me</d.Title></d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    drawer.finishAnimations()
    await drawer.drag(40, { duration: 600 })
    assert.true(drawer.isOpen, 'too slow and too short: it springs back')
  })
})
