import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PopoverHarness, the } from '@ember-joinery/test-support'
import PopoverHeadless from 'docs-app/examples/popover-headless'

module('Example | popover-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a popover of your own, placed by ember-primitives’ arguments, with an arrow', async function () {
    await render(<template><PopoverHeadless /></template>)
    const popover = new PopoverHarness()
    await popover.open()
    await popover.read('isShown').should.be.true()
    // `placed ${popover.side}`
    await the(['top', 'bottom'].includes(popover.side!)).should.be.true()
    // the yielded data says where
    await popover.read('title').should.equal(`Placed ${popover.side}`)
    await popover.read('description').should.equal('Escape or a press outside closes it.')
    // the arrow is placed
    await the(popover.arrow!.style.position).should.equal('absolute')

    await popover.clickClose()
    await popover.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
