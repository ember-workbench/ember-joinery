import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness, TitleBarHarness, WindowFrameHarness, the } from '@ember-joinery/test-support'
import WindowFrameSettings from 'docs-app/examples/window-frame-settings'

module('Example | window-frame-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('a settings window with its tabs in the title bar', async function () {
    await render(<template><WindowFrameSettings /></template>)
    const frame = new WindowFrameHarness()
    const bar = frame.find(TitleBarHarness)
    const tabs = new TabsHarness()

    await frame.read('variant').should.equal('settings')
    await frame.read('label').should.equal('Settings')
    // the tab list is in the centre of the title bar
    await the(bar.center!.contains(tabs.list)).should.be.true()
    await tabs.read('tabValues').should.eql(['general', 'appearance', 'advanced'])
    await tabs.read('selected').should.equal('general')
    // the panel is in the body
    await the(frame.body.contains(tabs.panel)).should.be.true()

    await tabs.select('appearance')
    await tabs.read('panelText').should.equal('Follow the appearance of the system.')
    await a11yAudit()
  })
})
