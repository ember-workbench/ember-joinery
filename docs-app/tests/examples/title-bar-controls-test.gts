import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TitleBarHarness, the } from '@ember-joinery/test-support'
import TitleBarControls from 'docs-app/examples/title-bar-controls'

module('Example | title-bar-controls', function (hooks) {
  setupRenderingTest(hooks)

  test('room for the native controls, and an inactive mock window', async function () {
    await render(<template><TitleBarControls /></template>)
    const start = new TitleBarHarness('start')
    const mock = new TitleBarHarness('mock')

    await start.read('controls').should.equal('start')
    // a real app draws no controls
    await start.read('trafficLights').should.be.null()
    await start.styleOf('element', 'padding-inline-start').should.equal('78px')
    await start.attributeOf('trailing', 'data-no-drag').should.not.be.null()

    await mock.read('controls').should.equal('none')
    await mock.read('isInactive').should.be.true()
    // a mock window draws decorative controls
    await the(Boolean(mock.trafficLights)).should.be.true()
    await a11yAudit()
  })
})
