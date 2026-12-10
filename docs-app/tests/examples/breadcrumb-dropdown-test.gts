import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, child } from '@ember-joinery/test-support'
import BreadcrumbDropdown from 'docs-app/examples/breadcrumb-dropdown'
import { ComponentsMenu } from 'docs-app/tests/helpers/harnesses/examples/breadcrumb-dropdown'

class ComponentsBreadcrumb extends BreadcrumbHarness {
  @child(ComponentsMenu) declare components: ComponentsMenu
}

module('Example | breadcrumb-dropdown', function (hooks) {
  setupRenderingTest(hooks)

  test('a crumb that opens a menu, between dot separators', async function () {
    await render(<template><BreadcrumbDropdown /></template>)
    const breadcrumb = new ComponentsBreadcrumb()
    await breadcrumb.read('links').should.eql(['Home'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await breadcrumb.components.tagNameOf('trigger').should.equal('button')
    await breadcrumb.components.textOf('trigger').should.equal('Components')
    // size-3.5
    await breadcrumb.components.styleOf('chevron', 'width').should.equal('14px')
    await a11yAudit()

    await breadcrumb.components.openWithKeyboard()
    await breadcrumb.components.read('items').should.eql(['Documentation', 'Themes', 'GitHub'])
    await breadcrumb.components.read('highlighted').should.equal('Documentation')
    await a11yAudit()
  })
})
