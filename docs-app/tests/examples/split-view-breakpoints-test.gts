import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SplitViewHarness, pressKey, the } from '@ember-joinery/test-support'
import SplitViewBreakpoints from 'docs-app/examples/split-view-breakpoints'

/** The projects view: a page object, with the buttons in its sidebar. */
class Projects extends SplitViewHarness {
  /** The button of a project in the sidebar, by its place in the list. */
  project(index: number): ButtonHarness {
    return new ButtonHarness({ within: this.sidebar, index })
  }
}

module('Example | split-view-breakpoints', function (hooks) {
  setupRenderingTest(hooks)

  test('compact: the sidebar is a menu over the detail', async function () {
    await render(
      <template>
        <div style="width: 400px"><SplitViewBreakpoints /></div>
      </template>,
    )
    const view = new Projects()

    await view.read('layout').should.equal('compact')
    await view.read('columnNames').should.eql(['detail'])
    await view.toggleSidebar()
    await view.read('sidebarLayout').should.equal('overlaid')
    await view.isFocusedAt('sidebar').should.be.true()
    await a11yAudit()
    await pressKey('Escape')
    await view.read('sidebarLayout').should.equal('hidden')
    await view.toggleSidebar()
    await view.project(1).click()
    await view.read('sidebarLayout').should.equal('hidden')
    await view.read('columnNames').should.eql(['detail'])
  })

  test('medium: two panes, with a narrow sidebar', async function () {
    await render(
      <template>
        <div style="width: 800px"><SplitViewBreakpoints /></div>
      </template>,
    )
    const view = new Projects()

    await view.read('layout').should.equal('medium')
    await view.read('columnNames').should.eql(['sidebar', 'detail'])
    await the(view.widthOf('sidebar')).should.equal(192)
    await view.textOf('detail').should.include('The layout is medium.')
    await a11yAudit()
  })

  test('expanded: the sidebar has its full width', async function () {
    await render(
      <template>
        <div style="width: 1200px"><SplitViewBreakpoints /></div>
      </template>,
    )
    const view = new Projects()

    await view.read('layout').should.equal('expanded')
    await the(view.widthOf('sidebar')).should.equal(256)
    await a11yAudit()
  })
})
