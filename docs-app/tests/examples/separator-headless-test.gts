import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness } from '@ember-joinery/test-support'
import SeparatorHeadless from 'docs-app/examples/separator-headless'

module('Example | separator-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('decorative slashes in a breadcrumb, and a semantic <hr>', async function () {
    await render(<template><SeparatorHeadless /></template>)
    const [first, second, rule] = SeparatorHarness.findAll()
    for (const slash of [first!, second!]) {
      await slash.tagNameOf().should.equal('li')
      await slash.textOf().should.equal('/')
      // skipped by assistive technology
      await slash.read('isDecorative').should.be.true()
    }
    await rule!.tagNameOf().should.equal('hr')
    await rule!.read('isDecorative').should.be.false()
    // an <hr>'s own role
    await rule!.read('role').should.equal('separator')
    await rule!.read('orientation').should.equal('horizontal')
    await a11yAudit()
  })
})
