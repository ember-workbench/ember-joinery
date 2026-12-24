import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import SeparatorMenu from 'docs-app/examples/separator-menu'

module('Example | separator-menu', function (hooks) {
  setupRenderingTest(hooks)

  test('vertical lines between menu items, the last one only on wider screens', async function () {
    await render(<template><SeparatorMenu /></template>)
    const [first, second] = SeparatorHarness.findAll()
    await first!.read('orientation').should.equal('vertical')
    await second!.read('orientation').should.equal('vertical')
    // as tall as the items
    await the(Number.parseFloat(await first!.styleOf('element', 'height')) > 20).should.be.true()
    // `hidden md:block`: the test page is wider than md (768px), so it shows.
    const wide = window.matchMedia('(min-width: 48rem)').matches
    await second!.styleOf('element', 'display').should.equal(wide ? 'block' : 'none')
    await the(getRootElement().textContent!.includes('Profile & security')).should.be.true()
    await a11yAudit()
  })
})
