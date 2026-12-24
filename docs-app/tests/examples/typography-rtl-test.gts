import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import TypographyRtl from 'docs-app/examples/typography-rtl'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/typography-rtl'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the logical classes put the rules and indents on the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><TypographyRtl /></DirectionProvider>
      </template>,
    )
    const example = new Example()
    await example.textOf('heading').should.equal('فرض الضرائب على الضحك: سجلات ضريبة النكتة')
    await example.read('subheadings').should.have.length(3)

    // border-s-2, on the right
    await example.styleOf('quote', 'border-right-width').should.equal('2px')
    await example.styleOf('quote', 'border-left-width').should.equal('0px')
    // ps-6, on the right
    await example.styleOf('quote', 'padding-right').should.equal('24px')
    // ms-6, on the right
    await example.styleOf('list', 'margin-right').should.equal('24px')

    const cell = await example.boxOf('cell')
    const row = await example.boxOf('row')
    // the first column is on the right
    await the(cell.right === row.right).should.be.true()
    await example.textOf('link').should.equal('خطة عبقرية')
    await a11yAudit()
  })
})
