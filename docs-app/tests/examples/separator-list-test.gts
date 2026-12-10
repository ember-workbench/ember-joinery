import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import SeparatorList from 'docs-app/examples/separator-list'
import { Page } from 'docs-app/tests/helpers/harnesses/examples/separator-list'

module('Example | separator-list', function (hooks) {
  setupRenderingTest(hooks)

  test('horizontal lines between the items of a list', async function () {
    await render(<template><SeparatorList /></template>)
    const separators = SeparatorHarness.findAll()
    await the(separators).should.have.length(2)
    const page = new Page()
    const { lists } = page
    await page.read('listTexts').should.eql(['Item 1 Value 1', 'Item 2 Value 2', 'Item 3 Value 3'])
    for (const [index, separator] of separators.entries()) {
      await separator.read('orientation').should.equal('horizontal')
      await separator.styleOf('element', 'height').should.equal('1px')
      // Each line sits between two items, with the column's gap-2 on either side.
      const above = await page.boxOf(lists[index]!)
      const below = await page.boxOf(lists[index + 1]!)
      const line = await separator.boxOf()
      // `line ${index + 1} is between`
      await the(above.bottom <= line.top && line.bottom <= below.top).should.be.true()
    }
    // m-0, as preflight's
    await page.styleOf(lists[0]!, 'margin-top').should.equal('0px')
    await a11yAudit()
  })
})
