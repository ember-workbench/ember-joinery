import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ZoetropeHarness, the } from '@ember-joinery/test-support'
import ZoetropeDemo from 'docs-app/examples/zoetrope-demo'

module('Example | zoetrope-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('sixty cards, a page at a time', async function () {
    await render(<template><ZoetropeDemo /></template>)
    const zoetrope = new ZoetropeHarness()
    await zoetrope.textOf('header').should.equal('Heading')
    await zoetrope.read('items').should.have.length(60)
    // at the start
    await zoetrope.read('canScrollLeft').should.be.false()
    await zoetrope.read('canScrollRight').should.be.true()

    const [firstInView] = zoetrope.visibleItems
    const inView = zoetrope.visibleItemCount
    await zoetrope.scrollRight()
    // it scrolled
    await the(zoetrope.scrolled > 0).should.be.true()
    // to other cards
    await the(zoetrope.visibleItems[0]).should.not.equal(firstInView)
    await zoetrope.read('canScrollLeft').should.be.true()

    const scrolled = zoetrope.scrolled
    await zoetrope.scrollLeft()
    // back a page
    await the(zoetrope.scrolled < scrolled).should.be.true()
    while (zoetrope.canScrollLeft) await zoetrope.scrollLeft()
    // and back to the start
    await zoetrope.read('scrolled').should.equal(0)
    await zoetrope.read('visibleItemCount').should.equal(inView)
    await a11yAudit()
  })
})
