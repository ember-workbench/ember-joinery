import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness } from '@ember-joinery/test-support'
import ImageEditHeadless from 'docs-app/examples/image-edit-headless'

class EditDemo extends Harness {
  static override component = 'image-edit-demo'

  get state(): string {
    return this.part('state').textContent!.replace(/\s+/g, ' ').trim()
  }

  async press(name: string): Promise<void> {
    const button = [...this.element.querySelectorAll('button')].find(b => b.textContent === name)
    await click(button!)
  }
}

module('Example | image-edit-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('each button makes a new edit, and undo goes back', async function (assert) {
    await render(<template><ImageEditHeadless /></template>)
    const demo = new EditDemo()
    assert.strictEqual(demo.state, 'Rotation 0°, crop 640 × 480 at 0, 0')
    await demo.press('Square')
    assert.strictEqual(demo.state, 'Rotation 0°, crop 480 × 480 at 80, 0')
    await demo.press('Width 200')
    assert.strictEqual(demo.state, 'Rotation 0°, crop 200 × 200 at 80, 0')
    await demo.press('Rotate right')
    assert.strictEqual(demo.state, 'Rotation 90°, crop 200 × 200 at 280, 80')
    await demo.press('Undo')
    assert.strictEqual(demo.state, 'Rotation 0°, crop 200 × 200 at 80, 0')
    await a11yAudit()
  })
})
