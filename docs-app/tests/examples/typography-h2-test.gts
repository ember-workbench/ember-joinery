import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH2 from 'docs-app/examples/typography-h2'
import { Page } from 'docs-app/tests/helpers/harnesses/examples/typography-h2'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-h2', function (hooks) {
  setupRenderingTest(hooks)

  test('a section heading with a rule under it', async function () {
    await render(<template><TypographyH2 /></template>)
    const page = new Page()
    await page.textOf('heading').should.equal('The People of the Kingdom')
    // text-3xl
    await page.styleOf('heading', 'font-size').should.equal('30px')
    // font-semibold
    await page.styleOf('heading', 'font-weight').should.equal('600')
    // border-b
    await page.styleOf('heading', 'border-bottom-width').should.equal('1px')
    // pb-2
    await page.styleOf('heading', 'padding-bottom').should.equal('8px')
    // first:mt-0
    await page.styleOf('heading', 'margin-top').should.equal('0px')
    await a11yAudit()
  })
})
