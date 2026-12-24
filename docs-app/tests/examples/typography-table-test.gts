import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyTable from 'docs-app/examples/typography-table'
import { Page } from 'docs-app/tests/helpers/harnesses/examples/typography-table'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-table', function (hooks) {
  setupRenderingTest(hooks)

  test('a bordered table, with every other row shaded', async function () {
    await render(<template><TypographyTable /></template>)
    const page = new Page()
    await page.read('headers').should.have.length(2)
    await page.read('headerTexts').should.eql(["King's Treasury", "People's happiness"])
    await page.read('rows').should.have.length(3)
    const [th] = page.headers
    // font-bold
    await page.styleOf(th!, 'font-weight').should.equal('700')
    // text-left
    await page.styleOf(th!, 'text-align').should.equal('left')
    // border
    await page.styleOf(th!, 'border-top-width').should.equal('1px')
    // px-4
    await page.styleOf(th!, 'padding-left').should.equal('16px')
    // py-2
    await page.styleOf(th!, 'padding-top').should.equal('8px')
    const [first, second] = page.rows
    // even:bg-muted
    await page
      .styleOf(second!, 'background-color')
      .should.not.equal(await page.styleOf(first!, 'background-color'))
    // w-full
    await page.read('tableWidth').should.equal(page.wrapperWidth)
    await a11yAudit()
  })
})
