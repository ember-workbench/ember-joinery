import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SwitchHarness } from '@ember-joinery/test-support'
import SwitchHeadless from 'docs-app/examples/switch-headless'

module('Example | switch-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a switch with styles of its own, whose thumb slides when it is on', async function () {
    await render(<template><SwitchHeadless /></template>)
    const wifi = new SwitchHarness()

    await wifi.read('label').should.equal('Wi-Fi')
    // the headless switch has no sizes
    await wifi.read('size').should.be.null()
    await wifi.attributeOf('thumb', 'data-state').should.equal('unchecked')

    await wifi.toggle()
    await wifi.read('isChecked').should.be.true()
    await wifi.attributeOf('thumb', 'data-state').should.equal('checked')
    for (const animation of wifi.thumb!.getAnimations()) animation.finish()
    // translate-x-4
    await wifi.styleOf('thumb', 'translate').should.equal('16px')
    await a11yAudit()
  })
})
