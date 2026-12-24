import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness } from '@ember-joinery/test-support'
import GestureHeadless from 'docs-app/examples/gesture-headless'

class GestureView extends Harness {
  static override component = 'gesture-view'
}

function pointer(target: Element, type: string, clientX: number, clientY: number) {
  target.dispatchEvent(
    new PointerEvent(type, {
      bubbles: true,
      pointerId: 1,
      pointerType: 'mouse',
      button: 0,
      buttons: type === 'pointerup' ? 0 : 1,
      clientX,
      clientY,
    }),
  )
}

module('Example | gesture-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a drag moves the box, and each gesture ends once', async function (assert) {
    await render(<template><GestureHeadless /></template>)
    const view = new GestureView()
    const inner = view.element.firstElementChild as HTMLElement
    const box = view.element.getBoundingClientRect()
    const [x, y] = [box.left + 20, box.top + 20]
    pointer(view.element, 'pointerdown', x, y)
    pointer(view.element, 'pointermove', x + 30, y + 10)
    pointer(view.element, 'pointerup', x + 30, y + 10)
    await settled()
    assert.strictEqual(inner.style.transform, 'translate(30px, 10px) scale(1)')
    assert.dom('[data-test-jn-part="count"]').hasText('Gestures: 1')
    await a11yAudit()
  })
})
