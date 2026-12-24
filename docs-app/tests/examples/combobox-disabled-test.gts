import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxDisabled from 'docs-app/examples/combobox-disabled'

module('Example | combobox-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('the input and its chevron are disabled, and the group fades', async function () {
    await render(<template><ComboboxDisabled /></template>)
    const combobox = new ComboboxHarness()
    await combobox.read('isDisabled').should.be.true()
    await combobox.attributeOf('trigger', 'disabled').should.not.be.null()
    await combobox.styleOf(combobox.part('input-group'), 'opacity').should.equal('0.5')
    await combobox.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
