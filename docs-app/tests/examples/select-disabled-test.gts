import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SelectHarness } from '@ember-joinery/test-support'
import SelectDisabled from 'docs-app/examples/select-disabled'

module('Example | select-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('the select is disabled: its trigger can’t be pressed or focused', async function () {
    await render(<template><SelectDisabled /></template>)
    const select = new SelectHarness()
    await select.read('isDisabled').should.be.true()
    await select.attributeOf('trigger', 'disabled').should.not.be.null()
    await select.styleOf('trigger', 'opacity').should.equal('0.5')
    await select.read('isOpen').should.be.false()
    await select.read('valueText').should.equal('Select a fruit')
    await a11yAudit()
  })
})
