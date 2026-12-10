import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BreadcrumbHarness, DropdownMenuHarness, child } from '@ember-joinery/test-support'
import BreadcrumbDemo from 'docs-app/examples/breadcrumb-demo'
import { EllipsisButton } from 'docs-app/tests/helpers/harnesses/examples/breadcrumb-demo'

/** The breadcrumb, with the menu its collapsed crumbs are in. */
class CollapsedBreadcrumb extends BreadcrumbHarness {
  @child(DropdownMenuHarness) declare menu: DropdownMenuHarness
}

module('Example | breadcrumb-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the collapsed crumbs are in a menu, behind a ghost button', async function () {
    await render(<template><BreadcrumbDemo /></template>)
    const breadcrumb = new CollapsedBreadcrumb()
    await breadcrumb.read('links').should.eql(['Home', 'Components'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    const button = new EllipsisButton({ within: breadcrumb })
    // the ellipsis is the button
    await button.locate('ellipsis').should.not.be.absent()
    // Its name is its hidden "Toggle menu": the ellipsis inside, "More" and all, is aria-hidden.
    await button.textOf('hiddenName').should.equal('Toggle menu')
    await button.attributeOf('ellipsis', 'aria-hidden').should.equal('true')
    await button.read('variant').should.equal('ghost')
    await button.read('size').should.equal('icon-sm')
    await breadcrumb.menu.read('trigger').should.equal(button.element)
    await a11yAudit()

    await breadcrumb.menu.open()
    await breadcrumb.menu.read('items').should.eql(['Documentation', 'Themes', 'GitHub'])
    await breadcrumb.menu.read('align').should.equal('start')
    await a11yAudit()
    await breadcrumb.menu.select('Themes')
    await breadcrumb.menu.read('isOpen').should.be.false()
    await button.read('isFocused').should.be.true()
    await a11yAudit()
  })
})
