import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the } from '@ember-joinery/test-support'
import PaginationRtl from 'docs-app/examples/pagination-rtl'
import { Pagination } from 'docs-app/tests/helpers/harnesses/examples/pagination-rtl'

module('Example | pagination-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('Arabic numerals, right to left, with the arrows mirrored', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><PaginationRtl /></DirectionProvider>
      </template>,
    )
    const pagination = new Pagination()

    await pagination.read('pages').should.eql(['١', '٢', '٣'])
    await pagination.read('current').should.equal('٢')
    await pagination.textOf('previous').should.equal('السابق')
    await pagination.attributeOf('previous', 'aria-label').should.equal('انتقل إلى السابق')
    await pagination.textOf('next').should.equal('التالي')
    await pagination.attributeOf('next', 'aria-label').should.equal('انتقل إلى التالي')
    const previous = await pagination.boxOf('previous')
    const next = await pagination.boxOf('next')
    // previous is on the right
    await the(previous.left > next.left).should.be.true()
    // its arrow points right
    await pagination.styleOf('previousArrow', 'rotate').should.equal('180deg')
    await a11yAudit()
  })
})
