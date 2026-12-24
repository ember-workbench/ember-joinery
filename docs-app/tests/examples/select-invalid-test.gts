import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, SelectHarness } from '@ember-joinery/test-support'
import SelectInvalid from 'docs-app/examples/select-invalid'

module('Example | select-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('the field and its trigger show the error', async function () {
    await render(<template><SelectInvalid /></template>)
    const field = new FieldHarness()
    await field.read('isInvalid').should.be.true()
    await field.read('label').should.equal('Fruit')
    await field.read('error').should.equal('Please select a fruit.')

    const select = new SelectHarness()
    await select.read('isInvalid').should.be.true()
    // named by the field’s label
    await select.read('label').should.equal('Fruit')
    await select.read('isPlaceholder').should.be.true()
    // the trigger’s border takes the field’s destructive colour
    await select
      .styleOf('trigger', 'border-top-color')
      .should.equal(await field.styleOf('element', 'color'))
    await a11yAudit()

    await select.open()
    await select.read('optionTexts').should.eql(['Apple', 'Banana', 'Blueberry'])
    await select.pressOption('apple')
    await select.read('valueText').should.equal('Apple')
    await a11yAudit()
  })
})
