import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, SelectHarness, the } from '@ember-joinery/test-support'
import FieldSelect from 'docs-app/examples/field-select'

module('Example | field-select', function (hooks) {
  setupRenderingTest(hooks)

  test('a department is chosen, in a field as wide as the select', async function () {
    await render(<template><FieldSelect /></template>)
    const field = new FieldHarness()
    await field.read('label').should.equal('Department')
    await field.read('description').should.equal('Select your department or area of work.')

    const select = new SelectHarness()
    await select.read('label').should.equal('Department')
    await select.read('valueText').should.equal('Choose department')
    // the field stretches the trigger
    await the(select.trigger.offsetWidth).should.equal(field.element.offsetWidth)
    await select.open()
    await select.read('optionTexts').should.have.length(8)
    await a11yAudit()
    await select.pressOption('support')
    await select.read('valueText').should.equal('Customer Support')
    await a11yAudit()
  })
})
