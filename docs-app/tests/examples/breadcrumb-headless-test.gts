import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, the } from '@ember-joinery/test-support'
import BreadcrumbHeadless from 'docs-app/examples/breadcrumb-headless'

module('Example | breadcrumb-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a named path whose slashes assistive technology skips', async function () {
    await render(<template><BreadcrumbHeadless /></template>)
    const breadcrumb = new BreadcrumbHarness()

    await breadcrumb.read('label').should.equal('Breadcrumb')
    await breadcrumb.read('items').should.eql(['Home', 'Docs', 'Breadcrumb'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await the(
      breadcrumb.separators.map(separator => separator.getAttribute('aria-hidden')),
    ).should.eql(['true', 'true'])
    await a11yAudit()
  })
})
