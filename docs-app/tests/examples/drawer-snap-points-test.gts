import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import DrawerSnapPoints from 'docs-app/examples/drawer-snap-points'
import { SnapDrawer } from 'docs-app/tests/helpers/harnesses/examples/drawer-snap-points'

module('Example | drawer-snap-points', function (hooks) {
  setupRenderingTest(hooks)

  test('it rests at 148px, 355px or all the way up, and its overlay comes in from the second', async function () {
    await render(<template><DrawerSnapPoints /></template>)
    const drawer = new SnapDrawer()
    const height = window.innerHeight
    await drawer.open()
    await drawer.afterOpening()
    await drawer.read('activeSnapPoint').should.equal('148px')
    // 148px of it showing
    await the(Math.round(drawer.offset)).should.equal(height - 148)
    await drawer.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('false')
    await drawer.textOf('liveRegion').should.equal('Resting at 148px')

    await drawer
      .findAll(ButtonHarness)
      .find(button => button.text === '355px')!
      .click()
    drawer.finishAnimations()
    await drawer.read('activeSnapPoint').should.equal('355px')
    await the(Math.round(drawer.offset)).should.equal(height - 355)
    await drawer.attributeOf('overlay', 'data-vaul-snap-points-overlay').should.equal('true')

    await drawer.drag(-(height - 405), { duration: 2400 })
    // dragged most of the way up, it goes all the way
    await drawer.read('activeSnapPoint').should.equal('1')
    drawer.finishAnimations()
    await drawer.read('offset').should.equal(0)
    await drawer.textOf('liveRegion').should.equal('Resting at 1')
    await a11yAudit()

    await drawer.pressEscape()
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
