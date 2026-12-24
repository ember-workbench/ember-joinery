import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ZoetropeHarness, the } from '@ember-joinery/test-support'
import ZoetropeCustomPlacement from 'docs-app/examples/zoetrope-custom-placement'

module('Example | zoetrope-custom-placement', function (hooks) {
  setupRenderingTest(hooks)

  test('its own buttons scroll it, and are disabled at their ends', async function () {
    await render(<template><ZoetropeCustomPlacement /></template>)
    const zoetrope = new ZoetropeHarness()
    // no default controls
    await zoetrope.read('controls').should.be.null()
    await zoetrope.textOf('leftButton').should.equal('<')
    await zoetrope.attributeOf('leftButton', 'aria-label').should.equal('Scroll left')
    await zoetrope.textOf('rightButton').should.equal('>')
    await zoetrope.read('canScrollLeft').should.be.false()

    await zoetrope.scrollRight()
    const scrolled = zoetrope.scrolled
    await the(scrolled > 0).should.be.true()
    await zoetrope.read('canScrollLeft').should.be.true()
    await zoetrope.scrollLeft()
    // back a page
    await the(zoetrope.scrolled < scrolled).should.be.true()
    while (zoetrope.canScrollLeft) await zoetrope.scrollLeft()
    // and back to the start
    await zoetrope.read('scrolled').should.equal(0)
    await a11yAudit()
  })
})
