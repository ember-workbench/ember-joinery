import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputHarness, TitleBarHarness, ToolbarHarness, the } from '@ember-joinery/test-support'
import TitleBarToolbar from 'docs-app/examples/title-bar-toolbar'

module('Example | title-bar-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('a toolbar in the centre and a search field at the end', async function () {
    await render(<template><TitleBarToolbar /></template>)
    const bar = new TitleBarHarness()
    const toolbar = bar.find(ToolbarHarness)
    const search = bar.find(InputHarness)

    await bar.read('title').should.equal('Mail')
    await toolbar.read('label').should.equal('Message')
    await toolbar.read('labels').should.eql(['Reply', 'Archive', 'Delete'])
    await the(bar.center!.contains(toolbar.element)).should.be.true()
    await the(bar.trailing!.contains(search.control)).should.be.true()

    await toolbar.focus()
    await toolbar.press('ArrowRight')
    // the arrow keys move in the toolbar
    await toolbar.read('focusedLabel').should.equal('Archive')

    await search.fillIn('invoice')
    await search.read('value').should.equal('invoice')
    await a11yAudit()
  })
})
