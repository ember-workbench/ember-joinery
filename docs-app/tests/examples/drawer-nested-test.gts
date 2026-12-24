import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DrawerHarness, the } from '@ember-joinery/test-support'
import DrawerNested from 'docs-app/examples/drawer-nested'

module('Example | drawer-nested', function (hooks) {
  setupRenderingTest(hooks)

  test('a second drawer steps the first back, and Back brings it forward', async function () {
    await render(<template><DrawerNested /></template>)
    const [outer] = DrawerHarness.findAll()
    await outer!.open()
    const inner = outer!.find(DrawerHarness)
    await inner.textOf('trigger').should.equal('Open the second drawer')
    await inner.open()
    await inner.read('label').should.equal('The second drawer')
    const scale = new DOMMatrixReadOnly(outer!.content!.style.transform).a
    // the first is scaled back
    await the(scale < 1).should.be.true()
    await a11yAudit()

    await inner.pressEscape()
    // Escape closes the second
    await inner.read('isOpen').should.be.false()
    // and leaves the first open
    await outer!.read('isOpen').should.be.true()
    // back on its trigger
    await inner.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
