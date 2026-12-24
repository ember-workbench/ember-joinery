import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness } from '@ember-joinery/test-support'
import BreadcrumbLink from 'docs-app/examples/breadcrumb-link'

module('Example | breadcrumb-link', function (hooks) {
  setupRenderingTest(hooks)

  test('your own links, made crumbs by the link modifier', async function () {
    await render(<template><BreadcrumbLink /></template>)
    const breadcrumb = new BreadcrumbHarness()

    await breadcrumb.read('links').should.eql(['Home', 'Components'])
    for (const link of breadcrumb.parts('link')) {
      await breadcrumb.classesOf(link).should.include('jn-breadcrumb-link')
      await breadcrumb.attributeOf(link, 'data-slot').should.equal('breadcrumb-link')
    }
    await breadcrumb.attributeOf(breadcrumb.link('Home'), 'href').should.equal('/')
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await a11yAudit()
  })
})
