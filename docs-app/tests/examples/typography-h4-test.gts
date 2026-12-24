import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH4 from 'docs-app/examples/typography-h4'
import { ExamplePage } from 'docs-app/tests/helpers/harnesses/examples/typography-h4'

module('Example | typography-h4', function (hooks) {
  setupRenderingTest(hooks)

  test('a minor heading', async function () {
    await render(<template><TypographyH4 /></template>)
    const page = new ExamplePage()
    await page.textOf('heading').should.equal('People stopped telling jokes')
    // text-xl
    await page.styleOf('heading', 'font-size').should.equal('20px')
    // font-semibold
    await page.styleOf('heading', 'font-weight').should.equal('600')
    await a11yAudit()
  })
})
