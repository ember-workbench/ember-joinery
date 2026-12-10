import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SidebarHarness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import SidebarGroupAction from 'docs-app/examples/sidebar-group-action'

module('Example | sidebar-group-action', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test("the group's action shows a toast", async function () {
    await render(<template><SidebarGroupAction /></template>)
    const sidebar = new SidebarHarness()
    await sidebar.read('groupLabels').should.eql(['Projects'])
    const action = sidebar.part('group-action')
    await sidebar.tagNameOf(action).should.equal('button')
    await sidebar.attributeOf(action, 'title').should.equal('Add Project')
    // named by its hidden label
    await sidebar.textOf(action).should.equal('Add Project')
    await sidebar
      .read('menuButtonLabels')
      .should.eql(['Design Engineering', 'Sales & Marketing', 'Travel'])

    await sidebar.locate(action).click()
    const toast = new ToasterHarness().toast()
    await toast.read('title').should.equal('You clicked the group action!')
    await toast.read('position').should.equal('bottom-left')
    // the Toaster's toastOptions className
    await toast.classesOf().should.include('ml-[160px]')
    await a11yAudit()
  })
})
