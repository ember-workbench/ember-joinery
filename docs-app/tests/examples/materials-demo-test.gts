import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SwitchHarness } from '@ember-joinery/test-support'
import MaterialsDemo from 'docs-app/examples/materials-demo'
import { MaterialsPage } from 'docs-app/tests/helpers/harnesses/examples/materials-demo'

module('Example | materials-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the four thicknesses are glass until the switch turns it off', async function () {
    await render(<template><MaterialsDemo /></template>)
    const glass = new SwitchHarness()
    const page = new MaterialsPage()
    await glass.read('isChecked').should.be.true()
    await page.read('thicknesses').should.eql(['ultrathin', 'thin', 'regular', 'thick'])
    // thicker blurs more
    await page.read('blurs').should.eql(['12', '20', '30', '40'])
    await glass.toggle()
    // opaque: no blur layer
    await page.read('layers').should.eql(['none', 'none', 'none', 'none'])
    await a11yAudit()
  })
})
