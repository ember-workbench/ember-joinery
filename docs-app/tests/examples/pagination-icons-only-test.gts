import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, PaginationHarness, SelectHarness } from '@ember-joinery/test-support'
import PaginationIconsOnly from 'docs-app/examples/pagination-icons-only'

module('Example | pagination-icons-only', function (hooks) {
  setupRenderingTest(hooks)

  test('a rows per page select beside previous and next, without page numbers', async function () {
    await render(<template><PaginationIconsOnly /></template>)
    const field = new FieldHarness()
    await field.read('orientation').should.equal('horizontal')
    await field.read('label').should.equal('Rows per page')

    const rows = new SelectHarness()
    await rows.read('label').should.equal('Rows per page')
    await rows.read('valueText').should.equal('25')
    await rows.open()
    await rows.read('optionTexts').should.eql(['10', '25', '50', '100'])
    await a11yAudit()
    await rows.pressOption('50')
    await rows.read('value').should.equal('50')

    const pagination = new PaginationHarness()
    // no page numbers
    await pagination.read('pages').should.eql([])
    await pagination.attributeOf('previous', 'aria-label').should.equal('Go to previous page')
    await pagination.attributeOf('next', 'aria-label').should.equal('Go to next page')
    await a11yAudit()
  })
})
