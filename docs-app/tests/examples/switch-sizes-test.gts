import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SwitchHarness, the } from '@ember-joinery/test-support'
import SwitchSizes from 'docs-app/examples/switch-sizes'

module('Example | switch-sizes', function (hooks) {
  setupRenderingTest(hooks)

  test('a small and a default switch', async function () {
    await render(<template><SwitchSizes /></template>)
    const [small, normal] = SwitchHarness.findAll()

    await small!.read('size').should.equal('sm')
    await normal!.read('size').should.equal('default')
    await small!.read('label').should.equal('Small')
    await the((await small!.boxOf()).width < (await normal!.boxOf()).width).should.be.true()
    await small!.toggle()
    await small!.read('isChecked').should.be.true()
    await a11yAudit()
  })
})
