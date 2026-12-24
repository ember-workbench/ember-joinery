import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PaginationHarness } from '@ember-joinery/test-support'
import PaginationSimple from 'docs-app/examples/pagination-simple'

module('Example | pagination-simple', function (hooks) {
  setupRenderingTest(hooks)

  test('five page links and nothing else', async function () {
    await render(<template><PaginationSimple /></template>)
    const pagination = new PaginationHarness()

    await pagination.read('pages').should.eql(['1', '2', '3', '4', '5'])
    await pagination.read('isCurrent', '2').should.be.true()
    await pagination.read('isCurrent', '5').should.be.false()
    await pagination.read('hasEllipsis').should.be.false()
    // no previous link
    await pagination.read('queryPart', 'previous').should.be.null()
    // no next link
    await pagination.read('queryPart', 'next').should.be.null()
    await a11yAudit()
  })
})
