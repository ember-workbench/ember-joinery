import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxInvalid from 'docs-app/examples/combobox-invalid'

module('Example | combobox-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('aria-invalid on the input marks it, and its group draws the error', async function () {
    await render(<template><ComboboxInvalid /></template>)
    const combobox = new ComboboxHarness()
    await combobox.read('isInvalid').should.be.true()
    const group = combobox.part('input-group')
    // a border colour of its own
    await combobox
      .styleOf(group, 'border-top-color')
      .should.not.equal(await combobox.styleOf('input', 'color'))
    await combobox.select('Remix')
    // it still works
    await combobox.read('inputValue').should.equal('Remix')
    await a11yAudit()
  })
})
