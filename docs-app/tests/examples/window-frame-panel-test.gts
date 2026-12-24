import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'
import WindowFramePanel from 'docs-app/examples/window-frame-panel'

module('Example | window-frame-panel', function (hooks) {
  setupRenderingTest(hooks)

  test('a utility panel and a HUD', async function () {
    await render(<template><WindowFramePanel /></template>)
    const panel = new WindowFrameHarness('panel')
    const hud = new WindowFrameHarness('hud')

    await panel.read('variant').should.equal('panel')
    await panel.read('label').should.equal('Inspector')
    await panel.find(TitleBarHarness).read('title').should.equal('Inspector')

    await hud.read('variant').should.equal('hud')
    await hud.read('label').should.equal('Colours')
    await hud.attributeOf('element', 'data-material').should.equal('hud')
    // the HUD is dark
    await hud
      .styleOf('element', 'background-color')
      .should.not.equal(await panel.styleOf('element', 'background-color'))
    await a11yAudit()
  })
})
