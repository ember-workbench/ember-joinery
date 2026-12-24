import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PaginationHarness } from '@ember-joinery/test-support'
import PaginationDemo from 'docs-app/examples/pagination-demo'

module('Example | pagination-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three pages, the second current, more after, and previous and next', async function () {
    await render(<template><PaginationDemo /></template>)
    const pagination = new PaginationHarness()

    await pagination.read('label').should.equal('pagination')
    await pagination.read('pages').should.eql(['1', '2', '3'])
    await pagination.read('current').should.equal('2')
    await pagination.attributeOf(pagination.page('2'), 'data-variant').should.equal('outline')
    await pagination.attributeOf(pagination.page('1'), 'data-variant').should.equal('ghost')
    await pagination.read('hasEllipsis').should.be.true()
    await pagination.attributeOf('previous', 'aria-label').should.equal('Go to previous page')
    await pagination.textOf('previous').should.equal('Previous')
    await pagination.attributeOf('next', 'aria-label').should.equal('Go to next page')
    await pagination.textOf('next').should.equal('Next')
    await a11yAudit()
  })
})
