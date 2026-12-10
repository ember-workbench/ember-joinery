import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographySmall from 'docs-app/examples/typography-small'
import { Page } from 'docs-app/tests/helpers/harnesses/examples/typography-small'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-small', function (hooks) {
  setupRenderingTest(hooks)

  test('small, medium-weight text on one line height', async function () {
    await render(<template><TypographySmall /></template>)
    const page = new Page()
    await page.textOf('small').should.equal('Email address')
    // text-sm
    await page.styleOf('small', 'font-size').should.equal('14px')
    // leading-none
    await page.styleOf('small', 'line-height').should.equal('14px')
    // font-medium
    await page.styleOf('small', 'font-weight').should.equal('500')
    await a11yAudit()
  })
})
