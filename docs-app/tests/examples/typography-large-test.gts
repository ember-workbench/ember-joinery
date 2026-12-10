import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyLarge from 'docs-app/examples/typography-large'
import { TypographyPage } from 'docs-app/tests/helpers/harnesses/examples/typography-large'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-large', function (hooks) {
  setupRenderingTest(hooks)

  test('large, semibold text', async function () {
    await render(<template><TypographyLarge /></template>)
    const page = new TypographyPage()
    await page.textOf('text').should.equal('Are you absolutely sure?')
    // text-lg
    await page.styleOf('text', 'font-size').should.equal('18px')
    // font-semibold
    await page.styleOf('text', 'font-weight').should.equal('600')
    await a11yAudit()
  })
})
