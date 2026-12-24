import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  StatusBarHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import WindowFrameDemo from 'docs-app/examples/window-frame-demo'

/** The inbox window: a page object, with the title bar over the sidebar and the one over the body. */
class InboxWindow extends WindowFrameHarness {
  @child(TitleBarHarness, { index: 0 }) declare sidebarBar: TitleBarHarness
  @child(TitleBarHarness, { index: 1 }) declare mainBar: TitleBarHarness
}

module('Example | window-frame-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a mock window with a full-height sidebar, a body and a status bar', async function () {
    await render(<template><WindowFrameDemo /></template>)
    const frame = new InboxWindow()
    const { sidebarBar, mainBar } = frame

    await frame.read('label').should.equal('Inbox')
    await frame.read('variant').should.equal('window')
    await frame.read('isFill').should.be.false()
    await frame.read('hasFullHeightSidebar').should.be.true()
    // the mock controls are over the sidebar
    await the(Boolean(sidebarBar.trafficLights)).should.be.true()
    await the(frame.sidebar.contains(sidebarBar.element)).should.be.true()
    await mainBar.read('title').should.equal('Inbox')
    await mainBar.find(ToolbarHarness).read('labels').should.eql(['Reply', 'Archive'])
    await frame.textOf('body').should.include('Welcome to Joinery')
    await frame.find(StatusBarHarness).read('items').should.eql(['3 messages', 'Updated now'])
    // the sidebar runs beside the title bar
    await the(Math.round((await frame.boxOf('sidebar')).top)).should.equal(
      Math.round((await frame.boxOf('titleBar')).top),
    )
    await a11yAudit()
  })
})
