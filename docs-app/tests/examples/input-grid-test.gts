import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldGroupHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputGrid from 'docs-app/examples/input-grid'

module('Example | input-grid', function (hooks) {
  setupRenderingTest(hooks)

  test('first and last name side by side', async function () {
    await render(<template><InputGrid /></template>)
    const [first, last] = new FieldGroupHarness().fields

    await first!.read('label').should.equal('First Name')
    await last!.read('label').should.equal('Last Name')
    const firstBox = await first!.boxOf()
    const lastBox = await last!.boxOf()
    // on one row
    await the(Math.round(firstBox.top)).should.equal(Math.round(lastBox.top))
    await the(lastBox.left > firstBox.right).should.be.true()
    await last!.find(InputHarness).fillIn('Lovelace')
    await last!.find(InputHarness).read('value').should.equal('Lovelace')
    await a11yAudit()
  })
})
