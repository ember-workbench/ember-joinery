import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DrawerHarness, tab } from '@ember-joinery/test-support'
import DrawerHeadless from 'docs-app/examples/drawer-headless'

module('Example | drawer-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the behaviour, with your own look', async function () {
    await render(<template><DrawerHeadless /></template>)
    const drawer = new DrawerHarness()
    await drawer.open()
    await drawer.read('isInTopLayer').should.be.true()
    await drawer.read('isModal').should.be.true()
    await drawer.read('label').should.equal('Move goal')
    await drawer.attributeOf('handle', 'data-vaul-handle').should.equal('')
    await drawer.isFocusedAt('content').should.be.true()
    await tab()
    // Tab goes to Done
    await drawer.isFocusedAt(drawer.part('close')).should.be.true()
    await a11yAudit()

    await drawer.afterOpening()
    await drawer.drag(30)
    // a short drag springs back
    await drawer.read('isOpen').should.be.true()
    await drawer.textOf('description').should.equal('Drag me down to close me: 0% of the way.')
    await drawer.locate(drawer.part('close')).click()
    await drawer.read('isOpen').should.be.false()
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
