import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, DropdownMenuHarness, child, the } from '@ember-joinery/test-support'
import BreadcrumbRtl from 'docs-app/examples/breadcrumb-rtl'

class ArabicBreadcrumb extends BreadcrumbHarness {
  @child(DropdownMenuHarness) declare components: DropdownMenuHarness
}

module('Example | breadcrumb-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left, its menu lined up with the crumb’s right', async function () {
    await render(<template><BreadcrumbRtl /></template>)
    const breadcrumb = new ArabicBreadcrumb()
    await breadcrumb.attributeOf('element', 'dir').should.equal('rtl')
    await breadcrumb.read('links').should.eql(['الرئيسية'])
    await breadcrumb.read('current').should.equal('مسار التنقل')
    await breadcrumb.components.open()
    await breadcrumb.components.read('items').should.eql(['التوثيق', 'السمات', 'جيت هاب'])
    // Measured at rest, once its zoom-in has run.
    for (const animation of breadcrumb.components.content!.getAnimations()) animation.finish()
    const trigger = await breadcrumb.components.boxOf('trigger')
    const content = await breadcrumb.components.boxOf('content')
    // start is the right edge
    await the(Math.abs(content.right - trigger.right) <= 1).should.be.true()
    await a11yAudit()
  })
})
