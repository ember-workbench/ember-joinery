import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DrawerHarness, the } from '@ember-joinery/test-support'
import DrawerSides from 'docs-app/examples/drawer-sides'

module('Example | drawer-sides', function (hooks) {
  setupRenderingTest(hooks)

  test('one drawer from each edge', async function () {
    await render(<template><DrawerSides /></template>)
    const drawers = DrawerHarness.findAll()
    await the(drawers.map(drawer => new ButtonHarness({ within: drawer }).text)).should.eql([
      'top',
      'right',
      'bottom',
      'left',
    ])

    for (const drawer of drawers) {
      await drawer.open()
      const direction = drawer.direction!
      drawer.finishAnimations()
      const rect = await drawer.boxOf('content')
      if (direction === 'top' || direction === 'bottom') {
        // `${direction}: at most half the screen`
        await the(rect.height <= window.innerHeight / 2 + 1).should.be.true()
      } else {
        // `${direction}: full height`
        await the(Math.round(rect.height)).should.equal(window.innerHeight)
      }
      if (direction === 'top') await the(rect.top).should.equal(0)
      if (direction === 'right') await the(Math.round(rect.right)).should.equal(window.innerWidth)
      if (direction === 'bottom')
        await the(Math.round(rect.bottom)).should.equal(window.innerHeight)
      if (direction === 'left') await the(rect.left).should.equal(0)
      // `${direction}: named by its title`
      await drawer.read('label').should.equal('Move Goal')
      await a11yAudit()
      await drawer
        .findAll(ButtonHarness)
        .find(button => button.text === 'Cancel')!
        .click()
      // `${direction}: its Cancel closes it`
      await drawer.read('isOpen').should.be.false()
    }
    await a11yAudit()
  })
})
