import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness } from '@ember-joinery/test-support'
import BreadcrumbSeparator from 'docs-app/examples/breadcrumb-separator'
import { DotIcon } from 'docs-app/tests/helpers/harnesses/examples/breadcrumb-separator'

module('Example | breadcrumb-separator', function (hooks) {
  setupRenderingTest(hooks)

  test('dots in place of the chevrons', async function () {
    await render(<template><BreadcrumbSeparator /></template>)
    const breadcrumb = new BreadcrumbHarness()

    await breadcrumb.read('items').should.eql(['Home', 'Components', 'Breadcrumb'])
    await breadcrumb.attributeOf(breadcrumb.link('Home'), 'href').should.equal('/')
    await breadcrumb.attributeOf(breadcrumb.link('Components'), 'href').should.equal('/components')
    for (const separator of breadcrumb.separators) {
      const dot = new DotIcon({ within: separator })
      await dot.read('isDecorative').should.be.true()
      // lucide's dot
      await dot.locate('circle').should.not.be.absent()
      // no chevron
      await dot.classesOf().should.not.include('jn-rtl-flip')
    }
    await a11yAudit()
  })
})
