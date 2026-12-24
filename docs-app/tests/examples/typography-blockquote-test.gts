import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyBlockquote from 'docs-app/examples/typography-blockquote'
import { TypographyPage } from 'docs-app/tests/helpers/harnesses/examples/typography-blockquote'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-blockquote', function (hooks) {
  setupRenderingTest(hooks)

  test('an italic quote with a rule on its start side', async function () {
    await render(<template><TypographyBlockquote /></template>)
    const page = new TypographyPage()
    await page.textOf('quote').should.include('everyone enjoys a good joke')
    await page.styleOf('quote', 'font-style').should.equal('italic')
    // border-l-2
    await page.styleOf('quote', 'border-left-width').should.equal('2px')
    // pl-6
    await page.styleOf('quote', 'padding-left').should.equal('24px')
    // mt-6
    await page.styleOf('quote', 'margin-top').should.equal('24px')
    await a11yAudit()
  })
})
