import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SidebarHarness } from '@ember-joinery/test-support'
import SidebarGroupCollapsible from 'docs-app/examples/sidebar-group-collapsible'
import { Collapsible } from 'docs-app/tests/helpers/harnesses/examples/sidebar-group-collapsible'

module('Example | sidebar-group-collapsible', function (hooks) {
  setupRenderingTest(hooks)

  test("the group's label opens and closes it", async function () {
    await render(<template><SidebarGroupCollapsible /></template>)
    const sidebar = new SidebarHarness()
    const help = sidebar.find(Collapsible)
    await help.tagNameOf('trigger').should.equal('button')
    await help.classesOf('trigger').should.include('jn-sidebar-group-label')
    // As upstream's asChild merges them, the CollapsibleTrigger's data-slot wins the label's.
    await help.attributeOf('trigger', 'data-slot').should.equal('collapsible-trigger')
    await help.attributeOf('trigger', 'data-sidebar').should.equal('group-label')
    await help.read('label').should.equal('Help')
    // open to start with
    await help.read('isOpen').should.be.true()
    await sidebar.read('menuButtonLabels').should.eql(['Support', 'Feedback'])
    // the chevron points up
    await help.styleOf('chevron', 'rotate').should.equal('180deg')

    await help.toggle()
    await help.read('isOpen').should.be.false()
    // its menu is hidden
    await sidebar.read('menuButtonLabels').should.eql([])
    await a11yAudit()
  })
})
